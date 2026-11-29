"""Genera un cliente Dart de la API a partir del contrato del back.

Hay dos: el de la app del personal (packages/embed_api, contrato `app`) y el del panel de
plataforma (packages/embed_backoffice_api, contrato `backoffice`). El contrato es la fuente
de verdad y está en embed-back. Este script:

1. Une el contrato, repartido en varios ficheros YAML, en un solo JSON.
2. Deja solo las operaciones apuntadas en su lista (tool/api_operations.txt o
   tool/backoffice_operations.txt) y los esquemas que esas operaciones usan. Así el cliente
   no arrastra código de pantallas que aún no existen.
3. Genera el paquete Dart y sus serializadores.

Falla si una operación apuntada ya no existe en el contrato: es la señal de que el back ha
cambiado y hay que revisar la pantalla que la usaba.

Uso:  python tool/generate_api.py [--target app|backoffice] [--contract RUTA] [--mvn RUTA] [--dart RUTA]
Solo usa la biblioteca estándar. Necesita Maven (con JDK) y el SDK de Dart.
"""

from __future__ import annotations

import argparse
import json
import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CONTRACTS = ROOT.parent / "embed-back/embed-back-model/src/main/resources/openapi"
# Qué cliente se genera: de qué contrato, con qué lista de operaciones y en qué paquete.
TARGETS = {
    "app": ("app/app-api.yaml", "tool/api_operations.txt", "embed_api"),
    "backoffice": ("backoffice/backoffice-api.yaml", "tool/backoffice_operations.txt", "embed_backoffice_api"),
}
POM = ROOT / "tool/api-client/pom.xml"
# La lista de operaciones y el paquete del cliente que se genera: se fijan en main(), según --target.
OPERATIONS_FILE: Path
CLIENT_DIR: Path
APP_PUBSPEC = ROOT / "apps/staff/pubspec.yaml"
SDK_LINE = re.compile(r"^  sdk: .+$", re.MULTILINE)
COPY_WITH_LINES = re.compile(r"^(import 'package:copy_with_extension/.*|@CopyWith\(\))\r?\n", re.MULTILINE)
HTTP_METHODS = ("get", "put", "post", "delete", "patch", "head", "options")
REF_PREFIX = "#/components/"


def main() -> int:
    args = parse_args()
    default_contract, operations, package = TARGETS[args.target]
    contract = Path(args.contract or CONTRACTS / default_contract).resolve()
    if not contract.is_file():
        return fail(f"No encuentro el contrato: {contract}")
    mvn = find_tool(args.mvn, "mvn")
    dart = find_tool(args.dart, "dart")

    global OPERATIONS_FILE, CLIENT_DIR
    OPERATIONS_FILE = ROOT / operations
    CLIENT_DIR = ROOT / "packages" / package
    build_dir = ROOT / "build/api" / args.target
    wanted = read_operations()
    bundle_dir = build_dir / "bundle"
    filtered = build_dir / "filtered.json"

    shutil.rmtree(build_dir, ignore_errors=True)
    run_generator(mvn, "bundle", contract=contract, bundleDir=bundle_dir)

    spec = json.loads((bundle_dir / "openapi.json").read_text(encoding="utf-8"))
    missing = keep_operations(spec, wanted)
    if missing:
        return fail("Estas operaciones ya no existen en el contrato: " + ", ".join(sorted(missing)))
    prune_components(spec)
    filtered.write_text(json.dumps(spec, ensure_ascii=False, indent=2), encoding="utf-8")

    shutil.rmtree(CLIENT_DIR, ignore_errors=True)
    run_generator(mvn, "dart", filteredSpec=filtered, clientDir=CLIENT_DIR, pubName=package)
    align_sdk_constraint()
    drop_copy_with()
    run([dart, "pub", "get"], cwd=CLIENT_DIR)
    run([dart, "run", "build_runner", "build", "--delete-conflicting-outputs"], cwd=CLIENT_DIR)

    schemas = len(spec.get("components", {}).get("schemas", {}))
    print(f"Cliente generado en {CLIENT_DIR.relative_to(ROOT)}: {len(wanted)} operaciones, {schemas} esquemas.")
    return 0


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Genera el cliente Dart de la API de embed.")
    parser.add_argument("--target", choices=sorted(TARGETS), default="app",
                        help="Qué cliente se genera: el de la app del personal o el del panel")
    parser.add_argument("--contract", help="Fichero raíz del contrato OpenAPI, si no es el de embed-back")
    parser.add_argument("--mvn", help="Ruta de Maven si no está en el PATH")
    parser.add_argument("--dart", help="Ruta de Dart si no está en el PATH")
    return parser.parse_args()


def find_tool(explicit: str | None, name: str) -> str:
    path = explicit or shutil.which(name)
    if not path:
        sys.exit(f"No encuentro '{name}' en el PATH. Indícalo con --{name}.")
    return path


def read_operations() -> set[str]:
    lines = OPERATIONS_FILE.read_text(encoding="utf-8").splitlines()
    wanted = {line.strip() for line in lines if line.strip() and not line.lstrip().startswith("#")}
    if not wanted:
        sys.exit(f"{OPERATIONS_FILE.name} no apunta ninguna operación.")
    return wanted


def keep_operations(spec: dict, wanted: set[str]) -> set[str]:
    """Quita del contrato las operaciones no apuntadas. Devuelve las apuntadas que no existen."""
    found: set[str] = set()
    for path in list(spec["paths"]):
        item = spec["paths"][path]
        for method in HTTP_METHODS:
            operation = item.get(method)
            if operation is None:
                continue
            if operation.get("operationId") in wanted:
                found.add(operation["operationId"])
            else:
                del item[method]
        if not any(method in item for method in HTTP_METHODS):
            del spec["paths"][path]
    used_tags = {tag for item in spec["paths"].values() for method in HTTP_METHODS
                 for tag in item.get(method, {}).get("tags", [])}
    spec["tags"] = [tag for tag in spec.get("tags", []) if tag["name"] in used_tags]
    return wanted - found


def prune_components(spec: dict) -> None:
    """Deja en components solo lo que alcanzan las operaciones que quedan."""
    components = spec.get("components", {})
    reached: set[tuple[str, str]] = set()
    pending = [spec["paths"]]
    while pending:
        for section, name in references(pending.pop()):
            if (section, name) not in reached and name in components.get(section, {}):
                reached.add((section, name))
                pending.append(components[section][name])
    for section in list(components):
        if section == "securitySchemes":
            continue
        components[section] = {name: value for name, value in components[section].items()
                               if (section, name) in reached}
        if not components[section]:
            del components[section]


def references(node):
    """Todas las referencias a components que hay dentro de un nodo del contrato."""
    if isinstance(node, dict):
        for key, value in node.items():
            if key == "$ref" and isinstance(value, str) and value.startswith(REF_PREFIX):
                section, _, name = value[len(REF_PREFIX):].partition("/")
                yield section, name
            else:
                yield from references(value)
    elif isinstance(node, list):
        for value in node:
            yield from references(value)


def align_sdk_constraint() -> None:
    """Pone en el cliente la misma versión de Dart que usa la app.

    La plantilla del generador declara una versión antigua, y con ella los serializadores
    que produce json_serializable no compilan.
    """
    app_sdk = SDK_LINE.search(APP_PUBSPEC.read_text(encoding="utf-8"))
    if app_sdk is None:
        sys.exit(f"No encuentro la versión de Dart en {APP_PUBSPEC}")
    pubspec = CLIENT_DIR / "pubspec.yaml"
    text, changes = SDK_LINE.subn(app_sdk.group(0), pubspec.read_text(encoding="utf-8"), count=1)
    if changes != 1:
        sys.exit(f"No encuentro la versión de Dart en {pubspec}")
    pubspec.write_text(text, encoding="utf-8")


def drop_copy_with() -> None:
    """Quita `copyWith` de los DTO generados.

    La plantilla lo añade a cada DTO. El frontal no modifica DTO (los convierte a su modelo
    de dominio), así que sería código sin uso; además fija una versión antigua de
    copy_with_extension que choca con otros paquetes de la app.
    """
    pubspec = CLIENT_DIR / "pubspec.yaml"
    lines = pubspec.read_text(encoding="utf-8").splitlines(keepends=True)
    kept = [line for line in lines if "copy_with_extension" not in line]
    if len(kept) == len(lines):
        sys.exit("El cliente generado ya no trae copy_with_extension: revisa drop_copy_with().")
    pubspec.write_text("".join(kept), encoding="utf-8")
    for model in (CLIENT_DIR / "lib/src/model").glob("*.dart"):
        source = model.read_text(encoding="utf-8")
        cleaned = COPY_WITH_LINES.sub("", source)
        if cleaned != source:
            model.write_text(cleaned, encoding="utf-8")


def run_generator(mvn: str, execution: str, **properties: Path | str) -> None:
    command = [mvn, "-q", "-f", str(POM), f"openapi-generator:generate@{execution}"]
    command += [f"-D{key}={value}" for key, value in properties.items()]
    run(command, cwd=ROOT)


def run(command: list[str], cwd: Path) -> None:
    result = subprocess.run(command, cwd=cwd)
    if result.returncode != 0:
        sys.exit(f"Ha fallado: {' '.join(command)}")


def fail(message: str) -> int:
    print(message, file=sys.stderr)
    return 1


if __name__ == "__main__":
    sys.exit(main())
