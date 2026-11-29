// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_summary_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClientSummaryResponse _$ClientSummaryResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ClientSummaryResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'fullName',
      'phone',
      'registrationLevel',
      'tags',
    ],
  );
  final val = ClientSummaryResponse(
    id: $checkedConvert('id', (v) => v as String),
    fullName: $checkedConvert('fullName', (v) => v as String),
    phone: $checkedConvert('phone', (v) => v as String),
    email: $checkedConvert('email', (v) => v as String?),
    identityDocumentNumber: $checkedConvert(
      'identityDocumentNumber',
      (v) => v as String?,
    ),
    registrationLevel: $checkedConvert(
      'registrationLevel',
      (v) => $enumDecode(_$ClientRegistrationLevelEnumMap, v),
    ),
    tags: $checkedConvert(
      'tags',
      (v) => (v as List<dynamic>)
          .map((e) => ClientTagResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$ClientSummaryResponseToJson(
  ClientSummaryResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'fullName': instance.fullName,
  'phone': instance.phone,
  'email': ?instance.email,
  'identityDocumentNumber': ?instance.identityDocumentNumber,
  'registrationLevel':
      _$ClientRegistrationLevelEnumMap[instance.registrationLevel]!,
  'tags': instance.tags.map((e) => e.toJson()).toList(),
};

const _$ClientRegistrationLevelEnumMap = {
  ClientRegistrationLevel.BASIC: 'BASIC',
  ClientRegistrationLevel.FULL: 'FULL',
};
