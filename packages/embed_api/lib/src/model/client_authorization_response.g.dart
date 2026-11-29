// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_authorization_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClientAuthorizationResponse _$ClientAuthorizationResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ClientAuthorizationResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['type', 'guardianRequired', 'upToDate', 'pending'],
  );
  final val = ClientAuthorizationResponse(
    type: $checkedConvert(
      'type',
      (v) => $enumDecode(_$AuthorizationTypeEnumMap, v),
    ),
    guardianRequired: $checkedConvert('guardianRequired', (v) => v as bool),
    decision: $checkedConvert(
      'decision',
      (v) => $enumDecodeNullable(_$AuthorizationDecisionEnumMap, v),
    ),
    decidedAt: $checkedConvert(
      'decidedAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    versionNumber: $checkedConvert(
      'versionNumber',
      (v) => (v as num?)?.toInt(),
    ),
    guardianName: $checkedConvert('guardianName', (v) => v as String?),
    guardianDocument: $checkedConvert('guardianDocument', (v) => v as String?),
    upToDate: $checkedConvert('upToDate', (v) => v as bool),
    pending: $checkedConvert('pending', (v) => v as bool),
    currentVersionNumber: $checkedConvert(
      'currentVersionNumber',
      (v) => (v as num?)?.toInt(),
    ),
    text: $checkedConvert('text', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$ClientAuthorizationResponseToJson(
  ClientAuthorizationResponse instance,
) => <String, dynamic>{
  'type': _$AuthorizationTypeEnumMap[instance.type]!,
  'guardianRequired': instance.guardianRequired,
  'decision': ?_$AuthorizationDecisionEnumMap[instance.decision],
  'decidedAt': ?instance.decidedAt?.toIso8601String(),
  'versionNumber': ?instance.versionNumber,
  'guardianName': ?instance.guardianName,
  'guardianDocument': ?instance.guardianDocument,
  'upToDate': instance.upToDate,
  'pending': instance.pending,
  'currentVersionNumber': ?instance.currentVersionNumber,
  'text': ?instance.text,
};

const _$AuthorizationTypeEnumMap = {
  AuthorizationType.PRIVACY_POLICY: 'PRIVACY_POLICY',
  AuthorizationType.CLINICAL_PHOTOS: 'CLINICAL_PHOTOS',
  AuthorizationType.MARKETING: 'MARKETING',
  AuthorizationType.PHOTO_PUBLICITY: 'PHOTO_PUBLICITY',
};

const _$AuthorizationDecisionEnumMap = {
  AuthorizationDecision.ACCEPTED: 'ACCEPTED',
  AuthorizationDecision.REJECTED: 'REJECTED',
};
