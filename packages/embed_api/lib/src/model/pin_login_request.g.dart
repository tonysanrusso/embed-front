// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pin_login_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PinLoginRequest _$PinLoginRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PinLoginRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['employeeId', 'pin']);
      final val = PinLoginRequest(
        employeeId: $checkedConvert('employeeId', (v) => v as String),
        pin: $checkedConvert('pin', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$PinLoginRequestToJson(PinLoginRequest instance) =>
    <String, dynamic>{'employeeId': instance.employeeId, 'pin': instance.pin};
