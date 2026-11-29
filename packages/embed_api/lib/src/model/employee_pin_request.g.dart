// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'employee_pin_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EmployeePinRequest _$EmployeePinRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('EmployeePinRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['pin']);
      final val = EmployeePinRequest(
        pin: $checkedConvert('pin', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$EmployeePinRequestToJson(EmployeePinRequest instance) =>
    <String, dynamic>{'pin': instance.pin};
