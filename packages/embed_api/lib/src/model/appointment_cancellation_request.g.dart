// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'appointment_cancellation_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppointmentCancellationRequest _$AppointmentCancellationRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AppointmentCancellationRequest', json, ($checkedConvert) {
  final val = AppointmentCancellationRequest(
    reason: $checkedConvert('reason', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$AppointmentCancellationRequestToJson(
  AppointmentCancellationRequest instance,
) => <String, dynamic>{'reason': ?instance.reason};
