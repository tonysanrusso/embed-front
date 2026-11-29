// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'slot_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SlotResponse _$SlotResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SlotResponse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['startsAt', 'endsAt', 'professionalId'],
      );
      final val = SlotResponse(
        startsAt: $checkedConvert(
          'startsAt',
          (v) => DateTime.parse(v as String),
        ),
        endsAt: $checkedConvert('endsAt', (v) => DateTime.parse(v as String)),
        professionalId: $checkedConvert('professionalId', (v) => v as String),
        roomId: $checkedConvert('roomId', (v) => v as String?),
        roomName: $checkedConvert('roomName', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$SlotResponseToJson(SlotResponse instance) =>
    <String, dynamic>{
      'startsAt': instance.startsAt.toIso8601String(),
      'endsAt': instance.endsAt.toIso8601String(),
      'professionalId': instance.professionalId,
      'roomId': ?instance.roomId,
      'roomName': ?instance.roomName,
    };
