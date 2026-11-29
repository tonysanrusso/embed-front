// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_import_row_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClientImportRowResponse _$ClientImportRowResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ClientImportRowResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['number', 'status', 'problems']);
  final val = ClientImportRowResponse(
    number: $checkedConvert('number', (v) => (v as num).toInt()),
    fullName: $checkedConvert('fullName', (v) => v as String?),
    phone: $checkedConvert('phone', (v) => v as String?),
    email: $checkedConvert('email', (v) => v as String?),
    documentType: $checkedConvert('documentType', (v) => v as String?),
    documentNumber: $checkedConvert('documentNumber', (v) => v as String?),
    birthDate: $checkedConvert('birthDate', (v) => v as String?),
    notes: $checkedConvert('notes', (v) => v as String?),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(_$ClientImportRowStatusEnumMap, v),
    ),
    problems: $checkedConvert(
      'problems',
      (v) => (v as List<dynamic>).map((e) => e as String).toList(),
    ),
    duplicateOfClientId: $checkedConvert(
      'duplicateOfClientId',
      (v) => v as String?,
    ),
    duplicateOfName: $checkedConvert('duplicateOfName', (v) => v as String?),
    duplicateOfRow: $checkedConvert(
      'duplicateOfRow',
      (v) => (v as num?)?.toInt(),
    ),
  );
  return val;
});

Map<String, dynamic> _$ClientImportRowResponseToJson(
  ClientImportRowResponse instance,
) => <String, dynamic>{
  'number': instance.number,
  'fullName': ?instance.fullName,
  'phone': ?instance.phone,
  'email': ?instance.email,
  'documentType': ?instance.documentType,
  'documentNumber': ?instance.documentNumber,
  'birthDate': ?instance.birthDate,
  'notes': ?instance.notes,
  'status': _$ClientImportRowStatusEnumMap[instance.status]!,
  'problems': instance.problems,
  'duplicateOfClientId': ?instance.duplicateOfClientId,
  'duplicateOfName': ?instance.duplicateOfName,
  'duplicateOfRow': ?instance.duplicateOfRow,
};

const _$ClientImportRowStatusEnumMap = {
  ClientImportRowStatus.VALID: 'VALID',
  ClientImportRowStatus.DUPLICATE: 'DUPLICATE',
  ClientImportRowStatus.INVALID: 'INVALID',
};
