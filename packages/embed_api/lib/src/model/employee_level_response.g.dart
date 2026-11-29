// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'employee_level_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EmployeeLevelResponse _$EmployeeLevelResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('EmployeeLevelResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['id', 'name', 'sortOrder', 'active']);
  final val = EmployeeLevelResponse(
    id: $checkedConvert('id', (v) => v as String),
    name: $checkedConvert('name', (v) => v as String),
    sortOrder: $checkedConvert('sortOrder', (v) => (v as num).toInt()),
    active: $checkedConvert('active', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$EmployeeLevelResponseToJson(
  EmployeeLevelResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'sortOrder': instance.sortOrder,
  'active': instance.active,
};
