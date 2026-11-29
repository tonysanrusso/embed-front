// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'employee_services_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EmployeeServicesRequest _$EmployeeServicesRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('EmployeeServicesRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['serviceIds']);
  final val = EmployeeServicesRequest(
    serviceIds: $checkedConvert(
      'serviceIds',
      (v) => (v as List<dynamic>).map((e) => e as String).toSet(),
    ),
  );
  return val;
});

Map<String, dynamic> _$EmployeeServicesRequestToJson(
  EmployeeServicesRequest instance,
) => <String, dynamic>{'serviceIds': instance.serviceIds.toList()};
