// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'employee_level_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EmployeeLevelRequest _$EmployeeLevelRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('EmployeeLevelRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['name']);
  final val = EmployeeLevelRequest(
    name: $checkedConvert('name', (v) => v as String),
    sortOrder: $checkedConvert('sortOrder', (v) => (v as num?)?.toInt() ?? 0),
    active: $checkedConvert('active', (v) => v as bool? ?? true),
  );
  return val;
});

Map<String, dynamic> _$EmployeeLevelRequestToJson(
  EmployeeLevelRequest instance,
) => <String, dynamic>{
  'name': instance.name,
  'sortOrder': ?instance.sortOrder,
  'active': ?instance.active,
};
