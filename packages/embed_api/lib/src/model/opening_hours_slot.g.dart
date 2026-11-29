// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'opening_hours_slot.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OpeningHoursSlot _$OpeningHoursSlotFromJson(Map<String, dynamic> json) =>
    $checkedCreate('OpeningHoursSlot', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['dayOfWeek', 'opensAt', 'closesAt'],
      );
      final val = OpeningHoursSlot(
        dayOfWeek: $checkedConvert('dayOfWeek', (v) => (v as num).toInt()),
        opensAt: $checkedConvert('opensAt', (v) => v as String),
        closesAt: $checkedConvert('closesAt', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$OpeningHoursSlotToJson(OpeningHoursSlot instance) =>
    <String, dynamic>{
      'dayOfWeek': instance.dayOfWeek,
      'opensAt': instance.opensAt,
      'closesAt': instance.closesAt,
    };
