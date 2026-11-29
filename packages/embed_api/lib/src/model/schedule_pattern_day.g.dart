// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'schedule_pattern_day.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SchedulePatternDay _$SchedulePatternDayFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SchedulePatternDay', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['weekIndex', 'dayOfWeek', 'shiftTemplateId'],
      );
      final val = SchedulePatternDay(
        weekIndex: $checkedConvert('weekIndex', (v) => (v as num).toInt()),
        dayOfWeek: $checkedConvert('dayOfWeek', (v) => (v as num).toInt()),
        shiftTemplateId: $checkedConvert('shiftTemplateId', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$SchedulePatternDayToJson(SchedulePatternDay instance) =>
    <String, dynamic>{
      'weekIndex': instance.weekIndex,
      'dayOfWeek': instance.dayOfWeek,
      'shiftTemplateId': instance.shiftTemplateId,
    };
