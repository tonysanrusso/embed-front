// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'room_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RoomRequest _$RoomRequestFromJson(Map<String, dynamic> json) => $checkedCreate(
  'RoomRequest',
  json,
  ($checkedConvert) {
    $checkKeys(json, requiredKeys: const ['name']);
    final val = RoomRequest(
      name: $checkedConvert('name', (v) => v as String),
      color: $checkedConvert('color', (v) => v as String?),
      sortOrder: $checkedConvert('sortOrder', (v) => (v as num?)?.toInt() ?? 0),
      active: $checkedConvert('active', (v) => v as bool? ?? true),
    );
    return val;
  },
);

Map<String, dynamic> _$RoomRequestToJson(RoomRequest instance) =>
    <String, dynamic>{
      'name': instance.name,
      'color': ?instance.color,
      'sortOrder': ?instance.sortOrder,
      'active': ?instance.active,
    };
