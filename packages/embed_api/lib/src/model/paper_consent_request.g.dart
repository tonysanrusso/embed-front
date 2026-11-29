// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'paper_consent_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PaperConsentRequest _$PaperConsentRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PaperConsentRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['photo']);
      final val = PaperConsentRequest(
        photo: $checkedConvert('photo', (v) => v as String),
        guardian: $checkedConvert(
          'guardian',
          (v) => v == null
              ? null
              : GuardianSignature.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$PaperConsentRequestToJson(
  PaperConsentRequest instance,
) => <String, dynamic>{
  'photo': instance.photo,
  'guardian': ?instance.guardian?.toJson(),
};
