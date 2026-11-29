// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'affected_appointment_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AffectedAppointmentResponse _$AffectedAppointmentResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AffectedAppointmentResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['appointment', 'reason', 'message']);
  final val = AffectedAppointmentResponse(
    appointment: $checkedConvert(
      'appointment',
      (v) => AppointmentResponse.fromJson(v as Map<String, dynamic>),
    ),
    reason: $checkedConvert(
      'reason',
      (v) => $enumDecode(_$AffectedReasonEnumMap, v),
    ),
    message: $checkedConvert('message', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$AffectedAppointmentResponseToJson(
  AffectedAppointmentResponse instance,
) => <String, dynamic>{
  'appointment': instance.appointment.toJson(),
  'reason': _$AffectedReasonEnumMap[instance.reason]!,
  'message': instance.message,
};

const _$AffectedReasonEnumMap = {
  AffectedReason.CENTER_CLOSED: 'CENTER_CLOSED',
  AffectedReason.OUT_OF_SHIFT: 'OUT_OF_SHIFT',
  AffectedReason.BLOCKED: 'BLOCKED',
};
