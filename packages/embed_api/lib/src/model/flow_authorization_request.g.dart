// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'flow_authorization_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FlowAuthorizationRequest _$FlowAuthorizationRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('FlowAuthorizationRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['type', 'accepted']);
  final val = FlowAuthorizationRequest(
    type: $checkedConvert(
      'type',
      (v) => $enumDecode(_$AuthorizationTypeEnumMap, v),
    ),
    accepted: $checkedConvert('accepted', (v) => v as bool),
    guardianName: $checkedConvert('guardianName', (v) => v as String?),
    guardianDocument: $checkedConvert('guardianDocument', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$FlowAuthorizationRequestToJson(
  FlowAuthorizationRequest instance,
) => <String, dynamic>{
  'type': _$AuthorizationTypeEnumMap[instance.type]!,
  'accepted': instance.accepted,
  'guardianName': ?instance.guardianName,
  'guardianDocument': ?instance.guardianDocument,
};

const _$AuthorizationTypeEnumMap = {
  AuthorizationType.PRIVACY_POLICY: 'PRIVACY_POLICY',
  AuthorizationType.CLINICAL_PHOTOS: 'CLINICAL_PHOTOS',
  AuthorizationType.MARKETING: 'MARKETING',
  AuthorizationType.PHOTO_PUBLICITY: 'PHOTO_PUBLICITY',
};
