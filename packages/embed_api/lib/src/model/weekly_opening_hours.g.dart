// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'weekly_opening_hours.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WeeklyOpeningHours _$WeeklyOpeningHoursFromJson(Map<String, dynamic> json) =>
    $checkedCreate('WeeklyOpeningHours', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['slots']);
      final val = WeeklyOpeningHours(
        slots: $checkedConvert(
          'slots',
          (v) => (v as List<dynamic>)
              .map((e) => OpeningHoursSlot.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$WeeklyOpeningHoursToJson(WeeklyOpeningHours instance) =>
    <String, dynamic>{'slots': instance.slots.map((e) => e.toJson()).toList()};
