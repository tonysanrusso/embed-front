import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/files/file_picker.dart';
import '../../../core/files/file_saver.dart';
import '../domain/model/client_import.dart';
import '../domain/model/settings_failure.dart';
import 'settings_ports.dart';

// No se descarta al dejar de mirarlo: subir y crear llevan su tiempo y, al acabar, todavía
// tiene que poner al día lo que se ve.
final clientImportEditorProvider = Provider<ClientImportEditor>(
  ClientImportEditor.new,
);

/// Importa fichas desde un archivo. Las operaciones lanzan `SettingsFailure`.
class ClientImportEditor {
  const ClientImportEditor(this._ref);

  final Ref _ref;

  /// Lo que acepta el servidor: un Excel o un CSV de hasta 5 MB.
  static const _maxBytes = 5 * 1024 * 1024;
  static const _mimeTypes = [
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    'application/vnd.ms-excel',
    'text/csv',
    'text/comma-separated-values',
    'application/csv',
  ];
  static const _templateName = 'plantilla-importacion.xlsx';

  /// Guarda la plantilla donde elija quien usa la tablet. Devuelve `false` si cierra el
  /// «Guardar como» sin elegir.
  Future<bool> saveTemplate() async {
    final gateway = _ref.read(clientImportGatewayProvider);
    final path = await gateway.fetchTemplate();
    try {
      return await _ref.read(fileSaverProvider)(
        path: path,
        name: _templateName,
        mimeType: _mimeTypes.first,
      );
    } on FileNotSaved {
      throw const SettingsFailure(SettingsFailureReason.unexpected);
    } finally {
      await gateway.discard(path);
    }
  }

  /// Deja elegir el archivo y lo sube. Devuelve cómo se ha leído, o `null` si se cierra
  /// el selector sin elegir. No crea ninguna ficha.
  Future<ClientImportPreview?> pick() async {
    final PickedFile? file;
    try {
      file = await _ref.read(filePickerProvider)(
        mimeTypes: _mimeTypes,
        maxBytes: _maxBytes,
      );
    } on FileNotRead {
      throw const SettingsFailure(SettingsFailureReason.importFileInvalid);
    }
    if (file == null) {
      return null;
    }
    return _ref
        .read(clientImportGatewayProvider)
        .upload(fileName: file.name, content: file.bytes);
  }

  /// Crea las fichas y devuelve cuántas. Con eso la puesta en marcha da el paso por hecho.
  Future<int> confirm(
    ClientImportPreview preview, {
    required bool includeDuplicates,
  }) async {
    final created = await _ref
        .read(clientImportGatewayProvider)
        .confirm(preview.id, includeDuplicates: includeDuplicates);
    _ref.invalidate(setupProgressProvider);
    return created;
  }
}
