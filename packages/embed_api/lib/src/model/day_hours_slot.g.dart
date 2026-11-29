// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'day_hours_slot.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DayHoursSlot _$DayHoursSlotFromJson(Map<String, dynamic> json) =>
    $checkedCreate('DayHoursSlot', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['opensAt', 'closesAt']);
      final val = DayHoursSlot(
        opensAt: $checkedConvert('opensAt', (v) => v as String),
        closesAt: $checkedConvert('closesAt', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$DayHoursSlotToJson(DayHoursSlot instance) =>
    <String, dynamic>{
      'opensAt': instance.opensAt,
      'closesAt': instance.closesAt,
    };
