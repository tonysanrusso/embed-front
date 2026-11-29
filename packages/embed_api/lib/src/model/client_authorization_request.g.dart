// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_authorization_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClientAuthorizationRequest _$ClientAuthorizationRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ClientAuthorizationRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['type', 'decision']);
  final val = ClientAuthorizationRequest(
    type: $checkedConvert(
      'type',
      (v) => $enumDecode(_$AuthorizationTypeEnumMap, v),
    ),
    decision: $checkedConvert(
      'decision',
      (v) => $enumDecode(_$AuthorizationDecisionEnumMap, v),
    ),
    guardianName: $checkedConvert('guardianName', (v) => v as String?),
    guardianDocument: $checkedConvert('guardianDocument', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$ClientAuthorizationRequestToJson(
  ClientAuthorizationRequest instance,
) => <String, dynamic>{
  'type': _$AuthorizationTypeEnumMap[instance.type]!,
  'decision': _$AuthorizationDecisionEnumMap[instance.decision]!,
  'guardianName': ?instance.guardianName,
  'guardianDocument': ?instance.guardianDocument,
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
