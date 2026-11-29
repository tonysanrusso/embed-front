import 'dart:ui' as ui;

import 'package:flutter/services.dart';

import 'image_picker.dart';

/// El selector de archivos de Android, a través del canal que atiende `MainActivity`.
const _channel = MethodChannel('embed/files');

Future<Uint8List?> pickImageWithSystemDialog({required int maxSide}) async {
  final Uint8List? chosen;
  try {
    chosen = await _channel.invokeMethod<Uint8List>('pickImage');
  } on PlatformException {
    throw const ImageNotRead();
  } on MissingPluginException {
    // Una plataforma sin ese canal: no hay con qué elegir.
    throw const ImageNotRead();
  }
  return chosen == null ? null : _fitted(chosen, maxSide);
}

/// La imagen en PNG, reducida si hace falta para que su lado mayor no pase de [maxSide].
/// Conserva la transparencia y las proporciones.
Future<Uint8List> _fitted(Uint8List bytes, int maxSide) async {
  try {
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    final descriptor = await ui.ImageDescriptor.encoded(buffer);
    final wide = descriptor.width >= descriptor.height;
    final shrink = descriptor.width > maxSide || descriptor.height > maxSide;
    final codec = await descriptor.instantiateCodec(
      targetWidth: shrink && wide ? maxSide : null,
      targetHeight: shrink && !wide ? maxSide : null,
    );
    final frame = await codec.getNextFrame();
    final png = await frame.image.toByteData(format: ui.ImageByteFormat.png);
    frame.image.dispose();
    codec.dispose();
    descriptor.dispose();
    buffer.dispose();
    if (png == null) {
      throw const ImageNotRead();
    }
    return png.buffer.asUint8List();
  } on ImageNotRead {
    rethrow;
  } on Object {
    // No es una imagen, o está dañada.
    throw const ImageNotRead();
  }
}
