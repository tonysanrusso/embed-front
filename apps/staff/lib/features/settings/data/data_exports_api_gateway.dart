import 'dart:io';

import 'package:embed_api/embed_api.dart' as dto;

import '../../../core/api/api_client.dart';
import '../domain/model/data_exports.dart';
import '../domain/port/data_exports_gateway.dart';
import 'settings_guard.dart';

/// Las copias de los datos del centro, contra la API de la app.
class DataExportsApiGateway implements DataExportsGateway {
  const DataExportsApiGateway(this._client);

  final ApiClient _client;

  @override
  Future<DataExports> exports() => guardSettings(() async {
    final exports = await _client.send(
      (api) => api.getAppExportsApi().listDataExports(),
    );
    return DataExports([
      for (final export in exports)
        DataExport(
          id: export.id,
          wholeCenter: export.scope == dto.DataExportScope.CENTER,
          clientName: export.clientName,
          status: switch (export.status) {
            dto.DataExportResponseStatusEnum.PREPARING =>
              DataExportStatus.preparing,
            dto.DataExportResponseStatusEnum.READY => DataExportStatus.ready,
            dto.DataExportResponseStatusEnum.FAILED => DataExportStatus.failed,
            dto.DataExportResponseStatusEnum.EXPIRED =>
              DataExportStatus.expired,
          },
          fileName: export.fileName,
          sizeBytes: export.sizeBytes,
          requestedBy: export.requestedByName,
          // Se enseñan en la hora de quien mira.
          requestedAt: export.requestedAt.toLocal(),
          availableUntil: export.availableUntil?.toLocal(),
        ),
    ]);
  });

  @override
  Future<void> requestCenterExport() => guardSettings(
    () => _client.send((api) => api.getAppExportsApi().requestCenterExport()),
  );

  @override
  Future<String> fetch(
    DataExport export, {
    required void Function(double? fraction) onProgress,
  }) => guardSettings(() async {
    // A un fichero y no a la memoria: con fotos, una copia pesa lo que pesan todas.
    final folder = await Directory.systemTemp.createTemp('embed-export-');
    final path = '${folder.path}${Platform.pathSeparator}${export.fileName}';
    try {
      // La operación `getDataExportFile` del contrato: el cliente generado la cargaría
      // entera en memoria, así que se pide por su ruta.
      await _client.download(
        '/app/center/exports/${export.id}/file',
        path,
        onProgress: onProgress,
      );
    } on Object {
      await folder.delete(recursive: true);
      rethrow;
    }
    return path;
  });

  @override
  Future<void> discard(String path) async {
    final folder = File(path).parent;
    if (await folder.exists()) {
      await folder.delete(recursive: true);
    }
  }
}
