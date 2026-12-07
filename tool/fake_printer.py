"""Una impresora de tickets de mentira, para probar la impresión sin tener la de verdad.

Escucha como una térmica de red (puerto 9100) y, en vez de imprimir, guarda en un PNG lo
que le llega, punto a punto: lo que se ve en el PNG es lo que habría salido en el papel.
Entiende lo que la app envía, y nada más: ESC @ (empezar de cero), GS v 0 (una imagen por
filas de puntos), ESC d (avanzar el papel) y GS V (cortarlo). Si le llega otra cosa, lo
dice.

Para usarla, en Ajustes > Caja y métodos de pago > Impresora de tickets se pone como
dirección la de este ordenador en la red (desde el emulador de Android, 10.0.2.2) y se
imprime una prueba. Si se cambia el puerto con --port, la app no lo encuentra: siempre
imprime en el 9100.

Uso:  python tool/fake_printer.py [--port 9100] [--out CARPETA]
Solo usa la biblioteca estándar.
"""

from __future__ import annotations

import argparse
import socket
import struct
import sys
import zlib
from datetime import datetime
from pathlib import Path

ESC = 0x1B
GS = 0x1D
# Los puntos por milímetro de una térmica de 203 puntos por pulgada.
DOTS_PER_MM = 203 / 25.4


class Ticket:
    """Lo que una conexión ha mandado imprimir."""

    def __init__(self) -> None:
        self.row_bytes = 0
        self.rows: list[bytes] = []
        self.feed_lines = 0
        self.cut = False
        self.unknown = 0

    def read(self, data: bytes) -> None:
        at = 0
        while at < len(data):
            if data[at : at + 2] == bytes([ESC, 0x40]):
                at += 2
            elif data[at : at + 4] == bytes([GS, 0x76, 0x30, 0x00]) and at + 8 <= len(data):
                row_bytes, rows = struct.unpack_from("<HH", data, at + 4)
                image = data[at + 8 : at + 8 + row_bytes * rows]
                if len(image) < row_bytes * rows:
                    raise ValueError(f"la imagen anuncia {row_bytes * rows} bytes y llegan {len(image)}")
                if self.row_bytes not in (0, row_bytes):
                    raise ValueError(f"el ancho cambia de {self.row_bytes} a {row_bytes} bytes a mitad del ticket")
                self.row_bytes = row_bytes
                self.rows += [image[row * row_bytes : (row + 1) * row_bytes] for row in range(rows)]
                at += 8 + row_bytes * rows
            elif data[at : at + 2] == bytes([ESC, 0x64]) and at + 3 <= len(data):
                self.feed_lines += data[at + 2]
                at += 3
            elif data[at : at + 2] == bytes([GS, 0x56]) and at + 3 <= len(data):
                self.cut = True
                at += 3
            else:
                self.unknown += 1
                at += 1

    def png(self) -> bytes:
        """El ticket en un PNG de un bit por punto: negro lo impreso, blanco el papel."""
        # En el PNG el bit a uno es blanco, al revés que en la impresora; cada fila lleva
        # delante su filtro, que es ninguno.
        raw = b"".join(b"\x00" + bytes(byte ^ 0xFF for byte in row) for row in self.rows)
        header = struct.pack(">IIBBBBB", self.row_bytes * 8, len(self.rows), 1, 0, 0, 0, 0)
        return b"\x89PNG\r\n\x1a\n" + _chunk(b"IHDR", header) + _chunk(b"IDAT", zlib.compress(raw)) + _chunk(b"IEND", b"")


def _chunk(kind: bytes, body: bytes) -> bytes:
    return struct.pack(">I", len(body)) + kind + body + struct.pack(">I", zlib.crc32(kind + body))


def receive(connection: socket.socket) -> bytes:
    """Todo lo que manda quien se ha conectado, hasta que cierra o deja de enviar."""
    connection.settimeout(5)
    received = bytearray()
    try:
        while chunk := connection.recv(65536):
            received += chunk
    except TimeoutError:
        pass
    return bytes(received)


def report(address: str, data: bytes, out: Path, number: int) -> bool:
    """Guarda lo que ha llegado en una conexión y lo cuenta. Devuelve si era un ticket."""
    ticket = Ticket()
    try:
        ticket.read(data)
    except ValueError as problem:
        print(f"De {address}: {len(data)} bytes que no se entienden: {problem}")
        return False
    if not ticket.rows:
        print(f"De {address}: {len(data)} bytes, sin nada que imprimir")
        return False
    path = out / f"ticket-{datetime.now():%Y%m%d-%H%M%S}-{number:03d}.png"
    path.write_bytes(ticket.png())
    width = ticket.row_bytes * 8
    print(
        f"De {address}: {width} x {len(ticket.rows)} puntos"
        f" ({width / DOTS_PER_MM:.0f} x {len(ticket.rows) / DOTS_PER_MM:.0f} mm),"
        f" avanza {ticket.feed_lines} líneas, {'corta el papel' if ticket.cut else 'NO corta el papel'}"
        + (f", {ticket.unknown} bytes que no se entienden" if ticket.unknown else "")
        + f" -> {path}"
    )
    return True


def main() -> int:
    parser = argparse.ArgumentParser(description="Una impresora de tickets de mentira: guarda en PNG lo que le llega.")
    parser.add_argument("--port", type=int, default=9100, help="el puerto en el que escucha (por defecto, 9100)")
    parser.add_argument("--out", type=Path, default=Path("tickets-impresos"), help="la carpeta en la que deja los PNG")
    arguments = parser.parse_args()
    arguments.out.mkdir(parents=True, exist_ok=True)

    with socket.create_server(("", arguments.port)) as server:
        # Con espera corta, para que Ctrl+C pare también en Windows.
        server.settimeout(0.5)
        print(f"Escuchando en el puerto {arguments.port}. Los tickets se guardan en {arguments.out.resolve()}")
        print("Para parar, Ctrl+C.", flush=True)
        tickets = 0
        try:
            while True:
                try:
                    connection, (address, _) = server.accept()
                except TimeoutError:
                    continue
                with connection:
                    data = receive(connection)
                if report(address, data, arguments.out, tickets + 1):
                    tickets += 1
                sys.stdout.flush()
        except KeyboardInterrupt:
            return 0


if __name__ == "__main__":
    sys.exit(main())
