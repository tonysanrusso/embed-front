// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_import_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClientImportResponse _$ClientImportResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ClientImportResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'fileName',
      'status',
      'totalRows',
      'validRows',
      'duplicateRows',
      'invalidRows',
      'rows',
    ],
  );
  final val = ClientImportResponse(
    id: $checkedConvert('id', (v) => v as String),
    fileName: $checkedConvert('fileName', (v) => v as String),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(_$ClientImportStatusEnumMap, v),
    ),
    totalRows: $checkedConvert('totalRows', (v) => (v as num).toInt()),
    validRows: $checkedConvert('validRows', (v) => (v as num).toInt()),
    duplicateRows: $checkedConvert('duplicateRows', (v) => (v as num).toInt()),
    invalidRows: $checkedConvert('invalidRows', (v) => (v as num).toInt()),
    importedCount: $checkedConvert(
      'importedCount',
      (v) => (v as num?)?.toInt(),
    ),
    importedAt: $checkedConvert(
      'importedAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    rows: $checkedConvert(
      'rows',
      (v) => (v as List<dynamic>)
          .map(
            (e) => ClientImportRowResponse.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$ClientImportResponseToJson(
  ClientImportResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'fileName': instance.fileName,
  'status': _$ClientImportStatusEnumMap[instance.status]!,
  'totalRows': instance.totalRows,
  'validRows': instance.validRows,
  'duplicateRows': instance.duplicateRows,
  'invalidRows': instance.invalidRows,
  'importedCount': ?instance.importedCount,
  'importedAt': ?instance.importedAt?.toIso8601String(),
  'rows': instance.rows.map((e) => e.toJson()).toList(),
};

const _$ClientImportStatusEnumMap = {
  ClientImportStatus.PREVIEW: 'PREVIEW',
  ClientImportStatus.IMPORTED: 'IMPORTED',
};
