// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'employee_block_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EmployeeBlockResponse _$EmployeeBlockResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('EmployeeBlockResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'employeeId', 'startsAt', 'endsAt', 'reason'],
  );
  final val = EmployeeBlockResponse(
    id: $checkedConvert('id', (v) => v as String),
    employeeId: $checkedConvert('employeeId', (v) => v as String),
    startsAt: $checkedConvert('startsAt', (v) => DateTime.parse(v as String)),
    endsAt: $checkedConvert('endsAt', (v) => DateTime.parse(v as String)),
    reason: $checkedConvert('reason', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$EmployeeBlockResponseToJson(
  EmployeeBlockResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'employeeId': instance.employeeId,
  'startsAt': instance.startsAt.toIso8601String(),
  'endsAt': instance.endsAt.toIso8601String(),
  'reason': instance.reason,
};
