// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pin_screen_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PinScreenResponse _$PinScreenResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PinScreenResponse', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['centerName', 'employees']);
      final val = PinScreenResponse(
        centerName: $checkedConvert('centerName', (v) => v as String),
        employees: $checkedConvert(
          'employees',
          (v) => (v as List<dynamic>)
              .map(
                (e) => PinEmployeeResponse.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$PinScreenResponseToJson(PinScreenResponse instance) =>
    <String, dynamic>{
      'centerName': instance.centerName,
      'employees': instance.employees.map((e) => e.toJson()).toList(),
    };
