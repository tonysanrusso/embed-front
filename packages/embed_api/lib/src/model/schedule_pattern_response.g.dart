// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'schedule_pattern_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SchedulePatternResponse _$SchedulePatternResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SchedulePatternResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'followsCenter',
      'id',
      'employeeId',
      'cycleWeeks',
      'validFrom',
      'days',
    ],
  );
  final val = SchedulePatternResponse(
    followsCenter: $checkedConvert('followsCenter', (v) => v as bool),
    id: $checkedConvert('id', (v) => v as String),
    employeeId: $checkedConvert('employeeId', (v) => v as String),
    cycleWeeks: $checkedConvert('cycleWeeks', (v) => (v as num).toInt()),
    validFrom: $checkedConvert('validFrom', (v) => v as String),
    validTo: $checkedConvert('validTo', (v) => v as String?),
    days: $checkedConvert(
      'days',
      (v) => (v as List<dynamic>)
          .map((e) => SchedulePatternDay.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$SchedulePatternResponseToJson(
  SchedulePatternResponse instance,
) => <String, dynamic>{
  'followsCenter': instance.followsCenter,
  'id': instance.id,
  'employeeId': instance.employeeId,
  'cycleWeeks': instance.cycleWeeks,
  'validFrom': instance.validFrom,
  'validTo': ?instance.validTo,
  'days': instance.days.map((e) => e.toJson()).toList(),
};
