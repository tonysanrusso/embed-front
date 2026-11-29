// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'employee_block_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EmployeeBlockRequest _$EmployeeBlockRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('EmployeeBlockRequest', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['employeeId', 'startsAt', 'endsAt', 'reason'],
  );
  final val = EmployeeBlockRequest(
    employeeId: $checkedConvert('employeeId', (v) => v as String),
    startsAt: $checkedConvert('startsAt', (v) => DateTime.parse(v as String)),
    endsAt: $checkedConvert('endsAt', (v) => DateTime.parse(v as String)),
    reason: $checkedConvert('reason', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$EmployeeBlockRequestToJson(
  EmployeeBlockRequest instance,
) => <String, dynamic>{
  'employeeId': instance.employeeId,
  'startsAt': instance.startsAt.toIso8601String(),
  'endsAt': instance.endsAt.toIso8601String(),
  'reason': instance.reason,
};
