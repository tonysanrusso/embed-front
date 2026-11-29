// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'center_update_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CenterUpdateRequest _$CenterUpdateRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CenterUpdateRequest', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['tradeName', 'ownerName', 'ownerEmail'],
      );
      final val = CenterUpdateRequest(
        tradeName: $checkedConvert('tradeName', (v) => v as String),
        ownerName: $checkedConvert('ownerName', (v) => v as String),
        ownerEmail: $checkedConvert('ownerEmail', (v) => v as String),
        ownerPhone: $checkedConvert('ownerPhone', (v) => v as String?),
        trialEndsOn: $checkedConvert('trialEndsOn', (v) => v as String?),
        paidUntil: $checkedConvert('paidUntil', (v) => v as String?),
        internalNotes: $checkedConvert('internalNotes', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$CenterUpdateRequestToJson(
  CenterUpdateRequest instance,
) => <String, dynamic>{
  'tradeName': instance.tradeName,
  'ownerName': instance.ownerName,
  'ownerEmail': instance.ownerEmail,
  'ownerPhone': ?instance.ownerPhone,
  'trialEndsOn': ?instance.trialEndsOn,
  'paidUntil': ?instance.paidUntil,
  'internalNotes': ?instance.internalNotes,
};
