// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'special_day_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SpecialDayRequest _$SpecialDayRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SpecialDayRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['slots']);
      final val = SpecialDayRequest(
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

Map<String, dynamic> _$SpecialDayRequestToJson(SpecialDayRequest instance) =>
    <String, dynamic>{
      'reason': ?instance.reason,
      'slots': instance.slots.map((e) => e.toJson()).toList(),
    };
