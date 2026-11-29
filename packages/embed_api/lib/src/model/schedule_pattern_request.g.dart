// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'schedule_pattern_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SchedulePatternRequest _$SchedulePatternRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SchedulePatternRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['cycleWeeks', 'validFrom', 'days']);
  final val = SchedulePatternRequest(
    followsCenter: $checkedConvert('followsCenter', (v) => v as bool? ?? false),
    cycleWeeks: $checkedConvert('cycleWeeks', (v) => (v as num).toInt()),
    validFrom: $checkedConvert('validFrom', (v) => v as String),
    days: $checkedConvert(
      'days',
      (v) => (v as List<dynamic>)
          .map((e) => SchedulePatternDay.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$SchedulePatternRequestToJson(
  SchedulePatternRequest instance,
) => <String, dynamic>{
  'followsCenter': ?instance.followsCenter,
  'cycleWeeks': instance.cycleWeeks,
  'validFrom': instance.validFrom,
  'days': instance.days.map((e) => e.toJson()).toList(),
};
