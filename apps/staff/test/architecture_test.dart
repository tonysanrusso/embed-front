import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Reglas de dependencias entre capas, comprobadas en cada ejecución de los tests.
///
/// Cada funcionalidad (`lib/features/<nombre>`) tiene cuatro capas:
/// `domain` (modelo y puertos), `application` (casos de uso y estado), `data`
/// (adaptadores hacia fuera) y `presentation` (pantallas).
void main() {
  final sources = _Sources.load();

  test('el dominio es Dart puro y no conoce a las demás capas', () {
    final violations = sources.importsOf(
      layer: 'domain',
      forbidden: (import) =>
          (import.isPackage && !import.isAnyOf(_sharedModel)) ||
          import.reaches('/application/') ||
          import.reaches('/data/') ||
          import.reaches('/presentation/') ||
          import.reaches('lib/core/') ||
          import.reaches('lib/app/'),
    );

    expect(violations, isEmpty);
  });

  test('el modelo que comparten las dos apps es Dart puro', () {
    final imports = [
      for (final file in Directory(
        '../../packages/embed_shared/lib/templates',
      ).listSync(recursive: true).whereType<File>())
        for (final line in file.readAsLinesSync())
          if (line.startsWith('import ')) '${file.path}: $line',
    ];

    expect(imports, isEmpty);
  });

  test('la aplicación no conoce el cliente de la API, los adaptadores ni las pantallas', () {
    final violations = sources.importsOf(
      layer: 'application',
      forbidden: (import) =>
          import.isAnyOf(_transportPackages) ||
          import.isAnyOf(_uiPackages) ||
          import.reaches('/data/') ||
          import.reaches('/presentation/') ||
          import.reaches('lib/core/api/'),
    );

    expect(violations, isEmpty);
  });

  test('las pantallas no conocen el cliente de la API ni los adaptadores', () {
    final violations = sources.importsOf(
      layer: 'presentation',
      forbidden: (import) =>
          import.isAnyOf(_transportPackages) ||
          import.reaches('/data/') ||
          import.reaches('lib/core/api/'),
    );

    expect(violations, isEmpty);
  });

  test(
    'los adaptadores no conocen las pantallas ni el estado de la aplicación',
    () {
      final violations = sources.importsOf(
        layer: 'data',
        forbidden: (import) =>
            import.isAnyOf(_uiPackages) ||
            import.reaches('/application/') ||
            import.reaches('/presentation/'),
      );

      expect(violations, isEmpty);
    },
  );

  test(
    'ninguna funcionalidad conoce el marco de la app, que es quien las compone',
    () {
      final violations = [
        for (final source in sources.all)
          for (final import in source.imports)
            if (import.reaches('lib/app/'))
              '${source.path} -> ${import.target}',
      ];

      expect(violations, isEmpty);
    },
  );

  test('una funcionalidad no depende de otra', () {
    final violations = [
      for (final source in sources.all)
        for (final import in source.imports)
          if (import.feature != null && import.feature != source.feature)
            '${source.path} -> ${import.target}',
    ];

    expect(violations, isEmpty);
  });

  test(
    'lo que un campo tiene mal se dice también con un toque de atención',
    () {
      // Un campo que puede decir lo que tiene mal va envuelto en `FieldNudge` (o en
      // `Nudge`, si no es un `TextField`): así avisa igual en toda la app. Un campo propio
      // que ya lo lleva dentro, como `AmountField`, no hace falta envolverlo otra vez.
      final field = RegExp(r'\b(TextField|TextFormField|AmountField)\(');
      final violations = <String>[];
      for (final file
          in Directory('lib')
              .listSync(recursive: true)
              .whereType<File>()
              .where((file) => file.path.endsWith('.dart'))) {
        final path = file.path.replaceAll(r'\', '/');
        if (path.contains('/l10n/')) {
          continue;
        }
        final source = file.readAsStringSync();
        for (final error in RegExp(r'\berrorText:').allMatches(source)) {
          final owner = field
              .allMatches(source, 0)
              .lastWhere(
                (match) => match.start < error.start,
                orElse: () => throw StateError('$path: errorText sin campo'),
              );
          if (owner.group(1) == 'AmountField') {
            continue;
          }
          final before = source.substring(
            owner.start < 160 ? 0 : owner.start - 160,
            owner.start,
          );
          if (!before.contains('Nudge(')) {
            final line = '\n'
                .allMatches(source.substring(0, error.start))
                .length;
            violations.add('$path:${line + 1}');
          }
        }
      }

      expect(violations, isEmpty);
    },
  );

  test('una opción secundaria no cambia solo el color de su texto: usa un tono con su fondo', () {
    // La forma y el color de un `TextButton` salen del tema; lo que quita algo o va
    // sobre oscuro usa `OptionTone`, que cambia el fondo a la vez que el texto.
    final own = RegExp(
      r'TextButton\.styleFrom\((?:[^()]|\([^()]*\))*?foregroundColor:',
    );
    final violations = <String>[];
    for (final root in ['lib', '../backoffice/lib']) {
      for (final file
          in Directory(root)
              .listSync(recursive: true)
              .whereType<File>()
              .where((file) => file.path.endsWith('.dart'))) {
        final source = file.readAsStringSync();
        for (final match in own.allMatches(source)) {
          final line = '\n'.allMatches(source.substring(0, match.start)).length;
          violations.add('${file.path}:${line + 1}');
        }
      }
    }

    expect(violations, isEmpty);
  });
}

// El cliente generado, la librería HTTP y los fallos de la API del paquete común: solo los
// adaptadores (`data`) los conocen.
/// Modelo que comparten las dos apps: Dart puro, como el dominio que lo importa.
const _sharedModel = [
  'package:embed_shared/templates/',
  'package:embed_shared/validation/',
];

const _transportPackages = [
  'package:embed_api/',
  'package:embed_shared/api/',
  'package:dio/',
];
const _uiPackages = ['package:material_ui/', 'package:flutter/widgets.dart'];

final _featurePath = RegExp(r'lib/features/([^/]+)/');

class _Sources {
  _Sources(this.all);

  factory _Sources.load() {
    final files = Directory('lib/features')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));
    return _Sources([for (final file in files) _Source.read(file)]);
  }

  final List<_Source> all;

  /// Importaciones prohibidas de una capa. Falla si la capa no tiene ningún fichero: una
  /// regla que no comprueba nada sería una regla mal escrita.
  List<String> importsOf({
    required String layer,
    required bool Function(_Import import) forbidden,
  }) {
    final layerSources = all.where((s) => s.path.contains('/$layer/')).toList();
    expect(
      layerSources,
      isNotEmpty,
      reason: 'no hay ficheros en la capa $layer',
    );
    return [
      for (final source in layerSources)
        for (final import in source.imports)
          if (forbidden(import)) '${source.path} -> ${import.target}',
    ];
  }
}

class _Source {
  _Source(this.path, this.imports);

  factory _Source.read(File file) {
    final path = file.path.replaceAll(r'\', '/');
    final directives = RegExp(
      r'''^import\s+['"]([^'"]+)['"]''',
      multiLine: true,
    ).allMatches(file.readAsStringSync());
    return _Source(path, [
      for (final match in directives) _Import.resolve(path, match.group(1)!),
    ]);
  }

  final String path;
  final List<_Import> imports;

  String? get feature => _featurePath.firstMatch(path)?.group(1);
}

class _Import {
  _Import(this.target);

  /// Deja las importaciones relativas como rutas desde la raíz del proyecto.
  factory _Import.resolve(String from, String uri) {
    if (uri.contains(':')) {
      return _Import(uri);
    }
    final resolved = Uri.parse(from).resolve(uri).path;
    return _Import(resolved);
  }

  final String target;

  bool get isPackage => target.startsWith('package:');

  bool isAnyOf(List<String> prefixes) => prefixes.any(target.startsWith);

  bool reaches(String fragment) =>
      !target.contains(':') && target.contains(fragment);

  String? get feature => _featurePath.firstMatch(target)?.group(1);
}
