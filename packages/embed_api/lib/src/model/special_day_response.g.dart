// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'special_day_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SpecialDayResponse _$SpecialDayResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SpecialDayResponse', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['date', 'slots']);
      final val = SpecialDayResponse(
        date: $checkedConvert('date', (v) => v as String),
        reason: $checkedConvert('reason', (v) => v as String?),
        slots: $checkedConvert(
          'slots',
          (v) => (v as List<dynamic>)
              .map((e) => DayHoursSlot.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$SpecialDayResponseToJson(SpecialDayResponse instance) =>
    <String, dynamic>{
      'date': instance.date,
      'reason': ?instance.reason,
      'slots': instance.slots.map((e) => e.toJson()).toList(),
    };
