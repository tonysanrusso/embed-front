// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'work_day_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WorkDayResponse _$WorkDayResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('WorkDayResponse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['employeeId', 'date', 'status', 'segments'],
      );
      final val = WorkDayResponse(
        employeeId: $checkedConvert('employeeId', (v) => v as String),
        date: $checkedConvert('date', (v) => v as String),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(_$WorkDayStatusEnumMap, v),
        ),
        segments: $checkedConvert(
          'segments',
          (v) => (v as List<dynamic>)
              .map((e) => TimeRange.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$WorkDayResponseToJson(WorkDayResponse instance) =>
    <String, dynamic>{
      'employeeId': instance.employeeId,
      'date': instance.date,
      'status': _$WorkDayStatusEnumMap[instance.status]!,
      'segments': instance.segments.map((e) => e.toJson()).toList(),
    };

const _$WorkDayStatusEnumMap = {
  WorkDayStatus.WORKING: 'WORKING',
  WorkDayStatus.OFF: 'OFF',
  WorkDayStatus.VACATION: 'VACATION',
  WorkDayStatus.LEAVE: 'LEAVE',
  WorkDayStatus.DAY_OFF: 'DAY_OFF',
};
