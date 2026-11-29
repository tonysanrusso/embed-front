// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'signed_document_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SignedDocumentResponse _$SignedDocumentResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SignedDocumentResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'clientId',
      'type',
      'templateVersionId',
      'method',
      'signedAt',
      'signerName',
      'sealed',
    ],
  );
  final val = SignedDocumentResponse(
    id: $checkedConvert('id', (v) => v as String),
    clientId: $checkedConvert('clientId', (v) => v as String),
    appointmentId: $checkedConvert('appointmentId', (v) => v as String?),
    lineId: $checkedConvert('lineId', (v) => v as String?),
    serviceName: $checkedConvert('serviceName', (v) => v as String?),
    type: $checkedConvert(
      'type',
      (v) => $enumDecode(_$SignedDocumentTypeEnumMap, v),
    ),
    templateVersionId: $checkedConvert('templateVersionId', (v) => v as String),
    method: $checkedConvert(
      'method',
      (v) => $enumDecode(_$SignatureMethodEnumMap, v),
    ),
    signedAt: $checkedConvert('signedAt', (v) => DateTime.parse(v as String)),
    signerName: $checkedConvert('signerName', (v) => v as String),
    guardianName: $checkedConvert('guardianName', (v) => v as String?),
    guardianDocument: $checkedConvert('guardianDocument', (v) => v as String?),
    professionalId: $checkedConvert('professionalId', (v) => v as String?),
    professionalName: $checkedConvert('professionalName', (v) => v as String?),
    professionalLicense: $checkedConvert(
      'professionalLicense',
      (v) => v as String?,
    ),
    professionalConfirmedAt: $checkedConvert(
      'professionalConfirmedAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    sealed_: $checkedConvert('sealed', (v) => v as bool),
    sealedAt: $checkedConvert(
      'sealedAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    sha256: $checkedConvert('sha256', (v) => v as String?),
  );
  return val;
}, fieldKeyMap: const {'sealed_': 'sealed'});

Map<String, dynamic> _$SignedDocumentResponseToJson(
  SignedDocumentResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'clientId': instance.clientId,
  'appointmentId': ?instance.appointmentId,
  'lineId': ?instance.lineId,
  'serviceName': ?instance.serviceName,
  'type': _$SignedDocumentTypeEnumMap[instance.type]!,
  'templateVersionId': instance.templateVersionId,
  'method': _$SignatureMethodEnumMap[instance.method]!,
  'signedAt': instance.signedAt.toIso8601String(),
  'signerName': instance.signerName,
  'guardianName': ?instance.guardianName,
  'guardianDocument': ?instance.guardianDocument,
  'professionalId': ?instance.professionalId,
  'professionalName': ?instance.professionalName,
  'professionalLicense': ?instance.professionalLicense,
  'professionalConfirmedAt': ?instance.professionalConfirmedAt
      ?.toIso8601String(),
  'sealed': instance.sealed_,
  'sealedAt': ?instance.sealedAt?.toIso8601String(),
  'sha256': ?instance.sha256,
};

const _$SignedDocumentTypeEnumMap = {
  SignedDocumentType.CONSENT: 'CONSENT',
  SignedDocumentType.HEALTH_QUESTIONNAIRE: 'HEALTH_QUESTIONNAIRE',
};

const _$SignatureMethodEnumMap = {
  SignatureMethod.TABLET: 'TABLET',
  SignatureMethod.PAPER: 'PAPER',
};
