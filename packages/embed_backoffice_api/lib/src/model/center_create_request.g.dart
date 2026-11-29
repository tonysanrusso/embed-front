// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'center_create_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CenterCreateRequest _$CenterCreateRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CenterCreateRequest', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'tradeName',
          'countryCode',
          'ownerName',
          'ownerEmail',
        ],
      );
      final val = CenterCreateRequest(
        tradeName: $checkedConvert('tradeName', (v) => v as String),
        countryCode: $checkedConvert('countryCode', (v) => v as String),
        ownerName: $checkedConvert('ownerName', (v) => v as String),
        ownerEmail: $checkedConvert('ownerEmail', (v) => v as String),
        ownerPhone: $checkedConvert('ownerPhone', (v) => v as String?),
        trialEndsOn: $checkedConvert('trialEndsOn', (v) => v as String?),
        internalNotes: $checkedConvert('internalNotes', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$CenterCreateRequestToJson(
  CenterCreateRequest instance,
) => <String, dynamic>{
  'tradeName': instance.tradeName,
  'countryCode': instance.countryCode,
  'ownerName': instance.ownerName,
  'ownerEmail': instance.ownerEmail,
  'ownerPhone': ?instance.ownerPhone,
  'trialEndsOn': ?instance.trialEndsOn,
  'internalNotes': ?instance.internalNotes,
};
