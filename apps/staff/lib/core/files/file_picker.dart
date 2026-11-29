import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Un archivo elegido en el dispositivo: cómo se llama y lo que lleva.
typedef PickedFile = ({String name, Uint8List bytes});

/// Deja elegir un archivo de los que hay en el dispositivo, o de los que este alcanza
/// (Drive, lo descargado del correo), de alguno de los tipos de [mimeTypes]. Devuelve
/// `null` si se cierra sin elegir, y lanza [FileNotRead] si lo elegido no se puede leer o
/// pesa más de [maxBytes].
typedef PickFile = Future<PickedFile?> Function({
  required List<String> mimeTypes,
  required int maxBytes,
});

/// Lo elegido no se puede leer, o pesa demasiado.
class FileNotRead implements Exception {
  const FileNotRead();
}

// Con qué se elige se decide en la raíz de composición (lib/app/composition.dart), y los
// tests ponen su doble: el de verdad es un diálogo del sistema.
final filePickerProvider = Provider<PickFile>(
  (ref) => throw UnimplementedError('filePickerProvider sin implementación'),
);
