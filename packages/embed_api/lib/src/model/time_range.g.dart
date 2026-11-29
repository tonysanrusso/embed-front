// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'time_range.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TimeRange _$TimeRangeFromJson(Map<String, dynamic> json) =>
    $checkedCreate('TimeRange', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['startsAt', 'endsAt']);
      final val = TimeRange(
        startsAt: $checkedConvert('startsAt', (v) => v as String),
        endsAt: $checkedConvert('endsAt', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$TimeRangeToJson(TimeRange instance) => <String, dynamic>{
  'startsAt': instance.startsAt,
  'endsAt': instance.endsAt,
};
