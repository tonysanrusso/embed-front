import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:embed_api/embed_api.dart' as dto;

import '../../../core/api/api_client.dart';
import '../domain/model/client_import.dart';
import '../domain/model/settings_failure.dart';
import '../domain/port/client_import_gateway.dart';
import 'settings_guard.dart';

/// La importación de fichas, contra la API de la app.
class ClientImportApiGateway implements ClientImportGateway {
  const ClientImportApiGateway(this._client);

  final ApiClient _client;

  static const _reasons = {
    'ERR-CLI-4227': SettingsFailureReason.importFileInvalid,
    'ERR-CLI-42212': SettingsFailureReason.importColumnsMissing,
    'ERR-CLI-42213': SettingsFailureReason.importTooManyRows,
  };

  @override
  Future<String> fetchTemplate() => guardSettings(() async {
    final bytes = await _client.send(
      (api) => api.getAppClientMaintenanceApi().getClientImportTemplate(),
    );
    final folder = await Directory.systemTemp.createTemp('embed-template-');
    final path = '${folder.path}${Platform.pathSeparator}plantilla.xlsx';
    await File(path).writeAsBytes(bytes);
    return path;
  });

  @override
  Future<void> discard(String path) async {
    final folder = File(path).parent;
    if (await folder.exists()) {
      await folder.delete(recursive: true);
    }
  }

  @override
  Future<ClientImportPreview> upload({
    required String fileName,
    required Uint8List content,
  }) => guardSettings(() async {
    final preview = await _client.send(
      (api) => api.getAppClientMaintenanceApi().uploadClientImport(
        clientImportRequest: dto.ClientImportRequest(
          fileName: fileName,
          content: base64Encode(content),
        ),
      ),
    );
    return ClientImportPreview(
      id: preview.id,
      fileName: preview.fileName,
      rows: [
        for (final row in preview.rows)
          ImportRow(
            number: row.number,
            status: switch (row.status) {
              dto.ClientImportRowStatus.VALID => ImportRowStatus.valid,
              dto.ClientImportRowStatus.DUPLICATE => ImportRowStatus.duplicate,
              dto.ClientImportRowStatus.INVALID => ImportRowStatus.invalid,
            },
            name: row.fullName,
            phone: row.phone,
            problems: row.problems,
            duplicateOfName: row.duplicateOfName,
            duplicateOfRow: row.duplicateOfRow,
          ),
      ],
    );
  }, reasons: _reasons);

  @override
  Future<int> confirm(String importId, {required bool includeDuplicates}) =>
      guardSettings(() async {
        final done = await _client.send(
          (api) => api.getAppClientMaintenanceApi().confirmClientImport(
            id: importId,
            clientImportConfirmationRequest:
                dto.ClientImportConfirmationRequest(
                  includeDuplicates: includeDuplicates,
                ),
          ),
        );
        return done.importedCount ?? 0;
      }, reasons: _reasons);
}
