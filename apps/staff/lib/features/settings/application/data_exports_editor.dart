import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/files/file_saver.dart';
import '../domain/model/data_exports.dart';
import '../domain/model/settings_failure.dart';
import 'settings_ports.dart';

// No se descarta al dejar de mirarlo: descargar lleva su tiempo y, al acabar, todavía
// tiene que borrar lo que ha descargado.
final dataExportsEditorProvider = Provider<DataExportsEditor>(
  DataExportsEditor.new,
);

/// Pide copias de los datos del centro y las saca de la app. Las operaciones lanzan
/// `SettingsFailure`.
class DataExportsEditor {
  const DataExportsEditor(this._ref);

  final Ref _ref;

  /// Pide la copia de todo el centro. Queda preparándose.
  Future<void> requestCenterExport() async {
    await _ref.read(dataExportsGatewayProvider).requestCenterExport();
    _ref.invalidate(dataExportsProvider);
  }

  /// Descarga una copia lista y la guarda donde elija quien usa la tablet. Devuelve
  /// `false` si cierra el «Guardar como» sin elegir. Lo descargado no se queda en la app.
  Future<bool> save(
    DataExport export, {
    required void Function(double? fraction) onProgress,
  }) async {
    final gateway = _ref.read(dataExportsGatewayProvider);
    final path = await gateway.fetch(export, onProgress: onProgress);
    try {
      return await _ref.read(fileSaverProvider)(
        path: path,
        name: export.fileName,
        mimeType: 'application/zip',
      );
    } on FileNotSaved {
      throw const SettingsFailure(SettingsFailureReason.unexpected);
    } finally {
      await gateway.discard(path);
    }
  }
}
