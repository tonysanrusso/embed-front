import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Saca de la app un archivo que ya está descargado: abre el «Guardar como» del sistema,
/// con [name] como nombre propuesto, y copia ahí el archivo de [path]. Quien usa la tablet
/// elige dónde va. Devuelve `false` si lo cierra sin guardar, y lanza [FileNotSaved] si
/// el sistema no puede escribirlo.
typedef SaveFileAs = Future<bool> Function({
  required String path,
  required String name,
  required String mimeType,
});

/// El sistema no ha podido guardar el archivo donde se le dijo.
class FileNotSaved implements Exception {
  const FileNotSaved();
}

// Con qué se guarda se decide en la raíz de composición (lib/app/composition.dart), y los
// tests ponen su doble: el de verdad es un diálogo del sistema.
final fileSaverProvider = Provider<SaveFileAs>(
  (ref) => throw UnimplementedError('fileSaverProvider sin implementación'),
);
