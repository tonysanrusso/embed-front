import 'package:flutter/services.dart';

import 'file_picker.dart';

/// El selector de archivos de Android, a través del canal que atiende `MainActivity`.
const _channel = MethodChannel('embed/files');

Future<PickedFile?> pickFileWithSystemDialog({
  required List<String> mimeTypes,
  required int maxBytes,
}) async {
  try {
    final chosen = await _channel.invokeMapMethod<String, Object?>('pickFile', {
      'mimeTypes': mimeTypes,
      'maxBytes': maxBytes,
    });
    if (chosen == null) {
      return null;
    }
    return (
      name: chosen['name']! as String,
      bytes: chosen['bytes']! as Uint8List,
    );
  } on PlatformException {
    throw const FileNotRead();
  } on MissingPluginException {
    // Una plataforma sin ese canal: no hay con qué elegir.
    throw const FileNotRead();
  }
}
