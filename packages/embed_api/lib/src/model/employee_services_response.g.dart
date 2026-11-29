// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'employee_services_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EmployeeServicesResponse _$EmployeeServicesResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('EmployeeServicesResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['serviceIds']);
  final val = EmployeeServicesResponse(
    serviceIds: $checkedConvert(
      'serviceIds',
      (v) => (v as List<dynamic>).map((e) => e as String).toSet(),
    ),
  );
  return val;
});

Map<String, dynamic> _$EmployeeServicesResponseToJson(
  EmployeeServicesResponse instance,
) => <String, dynamic>{'serviceIds': instance.serviceIds.toList()};
