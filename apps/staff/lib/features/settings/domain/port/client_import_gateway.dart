import 'dart:typed_data';

import '../model/client_import.dart';

/// Importar fichas desde un archivo. Las operaciones lanzan `SettingsFailure`.
abstract interface class ClientImportGateway {
  /// Descarga la plantilla de Excel a un fichero temporal del dispositivo y devuelve
  /// dónde ha quedado.
  Future<String> fetchTemplate();

  /// Borra el fichero temporal de la plantilla.
  Future<void> discard(String path);

  /// Sube el archivo y devuelve cómo se ha leído. No crea ninguna ficha.
  Future<ClientImportPreview> upload({
    required String fileName,
    required Uint8List content,
  });

  /// Crea las fichas de las filas que valen, y de las que parecen repetidas si se pide.
  /// Devuelve cuántas ha creado.
  Future<int> confirm(String importId, {required bool includeDuplicates});
}
