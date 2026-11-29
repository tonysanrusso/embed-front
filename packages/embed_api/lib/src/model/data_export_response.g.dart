// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'data_export_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DataExportResponse _$DataExportResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('DataExportResponse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'scope',
          'status',
          'fileName',
          'sizeBytes',
          'requestedBy',
          'requestedByName',
          'requestedAt',
        ],
      );
      final val = DataExportResponse(
        id: $checkedConvert('id', (v) => v as String),
        scope: $checkedConvert(
          'scope',
          (v) => $enumDecode(_$DataExportScopeEnumMap, v),
        ),
        clientId: $checkedConvert('clientId', (v) => v as String?),
        clientName: $checkedConvert('clientName', (v) => v as String?),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(_$DataExportResponseStatusEnumEnumMap, v),
        ),
        fileName: $checkedConvert('fileName', (v) => v as String),
        sizeBytes: $checkedConvert('sizeBytes', (v) => (v as num).toInt()),
        fileSha256: $checkedConvert('fileSha256', (v) => v as String?),
        availableUntil: $checkedConvert(
          'availableUntil',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        requestedBy: $checkedConvert('requestedBy', (v) => v as String),
        requestedByName: $checkedConvert('requestedByName', (v) => v as String),
        requestedAt: $checkedConvert(
          'requestedAt',
          (v) => DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$DataExportResponseToJson(DataExportResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'scope': _$DataExportScopeEnumMap[instance.scope]!,
      'clientId': ?instance.clientId,
      'clientName': ?instance.clientName,
      'status': _$DataExportResponseStatusEnumEnumMap[instance.status]!,
      'fileName': instance.fileName,
      'sizeBytes': instance.sizeBytes,
      'fileSha256': ?instance.fileSha256,
      'availableUntil': ?instance.availableUntil?.toIso8601String(),
      'requestedBy': instance.requestedBy,
      'requestedByName': instance.requestedByName,
      'requestedAt': instance.requestedAt.toIso8601String(),
    };

const _$DataExportScopeEnumMap = {
  DataExportScope.CENTER: 'CENTER',
  DataExportScope.CLIENT: 'CLIENT',
};

const _$DataExportResponseStatusEnumEnumMap = {
  DataExportResponseStatusEnum.PREPARING: 'PREPARING',
  DataExportResponseStatusEnum.READY: 'READY',
  DataExportResponseStatusEnum.FAILED: 'FAILED',
  DataExportResponseStatusEnum.EXPIRED: 'EXPIRED',
};
