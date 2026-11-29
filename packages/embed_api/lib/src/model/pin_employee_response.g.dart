// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pin_employee_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PinEmployeeResponse _$PinEmployeeResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PinEmployeeResponse', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['id', 'fullName', 'pinSet']);
      final val = PinEmployeeResponse(
        id: $checkedConvert('id', (v) => v as String),
        fullName: $checkedConvert('fullName', (v) => v as String),
        color: $checkedConvert('color', (v) => v as String?),
        pinSet: $checkedConvert('pinSet', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$PinEmployeeResponseToJson(
  PinEmployeeResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'fullName': instance.fullName,
  'color': ?instance.color,
  'pinSet': instance.pinSet,
};
