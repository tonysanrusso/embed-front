// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_link_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DeviceLinkRequest _$DeviceLinkRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('DeviceLinkRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['deviceName', 'deviceType']);
      final val = DeviceLinkRequest(
        deviceName: $checkedConvert('deviceName', (v) => v as String),
        deviceType: $checkedConvert(
          'deviceType',
          (v) => $enumDecode(_$DeviceTypeEnumMap, v),
        ),
      );
      return val;
    });

Map<String, dynamic> _$DeviceLinkRequestToJson(DeviceLinkRequest instance) =>
    <String, dynamic>{
      'deviceName': instance.deviceName,
      'deviceType': _$DeviceTypeEnumMap[instance.deviceType]!,
    };

const _$DeviceTypeEnumMap = {
  DeviceType.TABLET: 'TABLET',
  DeviceType.WEB: 'WEB',
};
