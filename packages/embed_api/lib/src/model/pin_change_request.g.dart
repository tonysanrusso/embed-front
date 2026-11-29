// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pin_change_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PinChangeRequest _$PinChangeRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PinChangeRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['newPin']);
      final val = PinChangeRequest(
        currentPin: $checkedConvert('currentPin', (v) => v as String?),
        newPin: $checkedConvert('newPin', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$PinChangeRequestToJson(PinChangeRequest instance) =>
    <String, dynamic>{
      'currentPin': ?instance.currentPin,
      'newPin': instance.newPin,
    };
