// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'schedule_exception_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ScheduleExceptionResponse _$ScheduleExceptionResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ScheduleExceptionResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'employeeId', 'startsOn', 'endsOn', 'type'],
  );
  final val = ScheduleExceptionResponse(
    id: $checkedConvert('id', (v) => v as String),
    employeeId: $checkedConvert('employeeId', (v) => v as String),
    startsOn: $checkedConvert('startsOn', (v) => v as String),
    endsOn: $checkedConvert('endsOn', (v) => v as String),
    type: $checkedConvert(
      'type',
      (v) => $enumDecode(_$ScheduleExceptionTypeEnumMap, v),
    ),
    shiftTemplateId: $checkedConvert('shiftTemplateId', (v) => v as String?),
    extraHours: $checkedConvert(
      'extraHours',
      (v) => v == null ? null : TimeRange.fromJson(v as Map<String, dynamic>),
    ),
    reason: $checkedConvert('reason', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$ScheduleExceptionResponseToJson(
  ScheduleExceptionResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'employeeId': instance.employeeId,
  'startsOn': instance.startsOn,
  'endsOn': instance.endsOn,
  'type': _$ScheduleExceptionTypeEnumMap[instance.type]!,
  'shiftTemplateId': ?instance.shiftTemplateId,
  'extraHours': ?instance.extraHours?.toJson(),
  'reason': ?instance.reason,
};

const _$ScheduleExceptionTypeEnumMap = {
  ScheduleExceptionType.VACATION: 'VACATION',
  ScheduleExceptionType.LEAVE: 'LEAVE',
  ScheduleExceptionType.DAY_OFF: 'DAY_OFF',
  ScheduleExceptionType.SHIFT_CHANGE: 'SHIFT_CHANGE',
  ScheduleExceptionType.EXTRA_HOURS: 'EXTRA_HOURS',
};
