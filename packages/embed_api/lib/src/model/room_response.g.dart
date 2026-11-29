// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'room_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RoomResponse _$RoomResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RoomResponse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['id', 'branchId', 'name', 'sortOrder', 'active'],
      );
      final val = RoomResponse(
        id: $checkedConvert('id', (v) => v as String),
        branchId: $checkedConvert('branchId', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        color: $checkedConvert('color', (v) => v as String?),
        sortOrder: $checkedConvert('sortOrder', (v) => (v as num).toInt()),
        active: $checkedConvert('active', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$RoomResponseToJson(RoomResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'branchId': instance.branchId,
      'name': instance.name,
      'color': ?instance.color,
      'sortOrder': instance.sortOrder,
      'active': instance.active,
    };
