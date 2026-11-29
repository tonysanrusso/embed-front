// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DeviceResponse _$DeviceResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('DeviceResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'name',
      'type',
      'status',
      'linkedAt',
      'currentDevice',
    ],
  );
  final val = DeviceResponse(
    id: $checkedConvert('id', (v) => v as String),
    name: $checkedConvert('name', (v) => v as String),
    type: $checkedConvert('type', (v) => $enumDecode(_$DeviceTypeEnumMap, v)),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(_$DeviceStatusEnumMap, v),
    ),
    linkedAt: $checkedConvert('linkedAt', (v) => DateTime.parse(v as String)),
    lastUsedAt: $checkedConvert(
      'lastUsedAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    unlinkedAt: $checkedConvert(
      'unlinkedAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    currentDevice: $checkedConvert('currentDevice', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$DeviceResponseToJson(DeviceResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'type': _$DeviceTypeEnumMap[instance.type]!,
      'status': _$DeviceStatusEnumMap[instance.status]!,
      'linkedAt': instance.linkedAt.toIso8601String(),
      'lastUsedAt': ?instance.lastUsedAt?.toIso8601String(),
      'unlinkedAt': ?instance.unlinkedAt?.toIso8601String(),
      'currentDevice': instance.currentDevice,
    };

const _$DeviceTypeEnumMap = {
  DeviceType.TABLET: 'TABLET',
  DeviceType.WEB: 'WEB',
};

const _$DeviceStatusEnumMap = {
  DeviceStatus.LINKED: 'LINKED',
  DeviceStatus.UNLINKED: 'UNLINKED',
};
