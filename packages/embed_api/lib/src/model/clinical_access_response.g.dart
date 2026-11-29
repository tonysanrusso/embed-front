// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'clinical_access_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClinicalAccessResponse _$ClinicalAccessResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ClinicalAccessResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'employeeId',
      'clientId',
      'resource',
      'accessedAt',
    ],
  );
  final val = ClinicalAccessResponse(
    id: $checkedConvert('id', (v) => v as String),
    employeeId: $checkedConvert('employeeId', (v) => v as String),
    employeeName: $checkedConvert('employeeName', (v) => v as String?),
    clientId: $checkedConvert('clientId', (v) => v as String),
    clientName: $checkedConvert('clientName', (v) => v as String?),
    resource: $checkedConvert(
      'resource',
      (v) => $enumDecode(_$ClinicalResourceEnumMap, v),
    ),
    resourceId: $checkedConvert('resourceId', (v) => v as String?),
    accessedAt: $checkedConvert(
      'accessedAt',
      (v) => DateTime.parse(v as String),
    ),
  );
  return val;
});

Map<String, dynamic> _$ClinicalAccessResponseToJson(
  ClinicalAccessResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'employeeId': instance.employeeId,
  'employeeName': ?instance.employeeName,
  'clientId': instance.clientId,
  'clientName': ?instance.clientName,
  'resource': _$ClinicalResourceEnumMap[instance.resource]!,
  'resourceId': ?instance.resourceId,
  'accessedAt': instance.accessedAt.toIso8601String(),
};

const _$ClinicalResourceEnumMap = {
  ClinicalResource.RECORD: 'RECORD',
  ClinicalResource.DOCUMENT: 'DOCUMENT',
  ClinicalResource.QUESTIONNAIRE: 'QUESTIONNAIRE',
  ClinicalResource.NOTE: 'NOTE',
  ClinicalResource.PHOTO: 'PHOTO',
};
