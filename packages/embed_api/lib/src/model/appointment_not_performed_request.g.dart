// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'appointment_not_performed_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppointmentNotPerformedRequest _$AppointmentNotPerformedRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AppointmentNotPerformedRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['reason']);
  final val = AppointmentNotPerformedRequest(
    reason: $checkedConvert('reason', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$AppointmentNotPerformedRequestToJson(
  AppointmentNotPerformedRequest instance,
) => <String, dynamic>{'reason': instance.reason};
