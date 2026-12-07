// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'handover_left_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HandoverLeftResponse _$HandoverLeftResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('HandoverLeftResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['appointment', 'message']);
  final val = HandoverLeftResponse(
    appointment: $checkedConvert(
      'appointment',
      (v) => AppointmentResponse.fromJson(v as Map<String, dynamic>),
    ),
    message: $checkedConvert('message', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$HandoverLeftResponseToJson(
  HandoverLeftResponse instance,
) => <String, dynamic>{
  'appointment': instance.appointment.toJson(),
  'message': instance.message,
};
