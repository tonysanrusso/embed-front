import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Deja elegir una imagen de las que hay en el dispositivo y la devuelve lista para
/// guardarse: en PNG y, si era más grande, reducida para que su lado mayor no pase de
/// [maxSide] píxeles. Devuelve `null` si se cierra sin elegir, y lanza [ImageNotRead] si lo
/// elegido no se puede leer como imagen.
typedef PickImage = Future<Uint8List?> Function({required int maxSide});

/// Lo elegido no es una imagen que se pueda leer, o pesa demasiado.
class ImageNotRead implements Exception {
  const ImageNotRead();
}

// Con qué se elige se decide en la raíz de composición (lib/app/composition.dart), y los
// tests ponen su doble: el de verdad es un diálogo del sistema.
final imagePickerProvider = Provider<PickImage>(
  (ref) => throw UnimplementedError('imagePickerProvider sin implementación'),
);
