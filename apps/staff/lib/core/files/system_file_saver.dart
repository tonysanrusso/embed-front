import 'package:flutter/services.dart';

import 'file_saver.dart';

/// El «Guardar como» de Android, a través del canal que atiende `MainActivity`. El archivo
/// se copia en nativo, de fichero a fichero: no pasa por la memoria de la app, así que
/// vale para uno grande.
const _channel = MethodChannel('embed/files');

Future<bool> saveFileWithSystemDialog({
  required String path,
  required String name,
  required String mimeType,
}) async {
  try {
    final saved = await _channel.invokeMethod<bool>('saveAs', {
      'path': path,
      'name': name,
      'mimeType': mimeType,
    });
    return saved ?? false;
  } on PlatformException {
    throw const FileNotSaved();
  } on MissingPluginException {
    // Una plataforma sin ese canal: no hay con qué guardar.
    throw const FileNotSaved();
  }
}
