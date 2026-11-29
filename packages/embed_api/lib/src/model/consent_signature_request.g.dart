// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'consent_signature_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ConsentSignatureRequest _$ConsentSignatureRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ConsentSignatureRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['signature']);
  final val = ConsentSignatureRequest(
    signature: $checkedConvert('signature', (v) => v as String),
    guardian: $checkedConvert(
      'guardian',
      (v) => v == null
          ? null
          : GuardianSignature.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$ConsentSignatureRequestToJson(
  ConsentSignatureRequest instance,
) => <String, dynamic>{
  'signature': instance.signature,
  'guardian': ?instance.guardian?.toJson(),
};
