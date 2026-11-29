// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_link_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DeviceLinkResponse _$DeviceLinkResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('DeviceLinkResponse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['deviceId', 'deviceToken', 'centerId'],
      );
      final val = DeviceLinkResponse(
        deviceId: $checkedConvert('deviceId', (v) => v as String),
        deviceToken: $checkedConvert('deviceToken', (v) => v as String),
        centerId: $checkedConvert('centerId', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$DeviceLinkResponseToJson(DeviceLinkResponse instance) =>
    <String, dynamic>{
      'deviceId': instance.deviceId,
      'deviceToken': instance.deviceToken,
      'centerId': instance.centerId,
    };
