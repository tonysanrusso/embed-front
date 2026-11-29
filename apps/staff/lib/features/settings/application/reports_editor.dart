import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/files/file_saver.dart';
import '../domain/model/report.dart';
import '../domain/model/settings_failure.dart';
import 'settings_ports.dart';

// No se descarta al dejar de mirarlo: descargar lleva su tiempo y, al acabar, todavía
// tiene que borrar lo que ha descargado.
final reportsEditorProvider = Provider<ReportsEditor>(ReportsEditor.new);

/// Saca de la app un informe en Excel. Las operaciones lanzan `SettingsFailure`.
class ReportsEditor {
  const ReportsEditor(this._ref);

  final Ref _ref;

  /// Descarga el informe y lo guarda donde elija quien usa la tablet, con [name] como
  /// nombre propuesto. Devuelve `false` si cierra el «Guardar como» sin elegir.
  Future<bool> saveExport(ReportQuery query, {required String name}) async {
    final gateway = _ref.read(reportsGatewayProvider);
    final path = await gateway.fetchExport(query);
    try {
      return await _ref.read(fileSaverProvider)(
        path: path,
        name: name,
        mimeType:
            'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      );
    } on FileNotSaved {
      throw const SettingsFailure(SettingsFailureReason.unexpected);
    } finally {
      await gateway.discard(path);
    }
  }
}
