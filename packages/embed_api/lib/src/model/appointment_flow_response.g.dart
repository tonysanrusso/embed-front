// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'appointment_flow_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppointmentFlowResponse _$AppointmentFlowResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AppointmentFlowResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['appointment', 'steps', 'lines']);
  final val = AppointmentFlowResponse(
    appointment: $checkedConvert(
      'appointment',
      (v) => AppointmentResponse.fromJson(v as Map<String, dynamic>),
    ),
    steps: $checkedConvert(
      'steps',
      (v) => (v as List<dynamic>)
          .map((e) => FlowStep.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    nextStepId: $checkedConvert('nextStepId', (v) => v as String?),
    lines: $checkedConvert(
      'lines',
      (v) => (v as List<dynamic>)
          .map((e) => FlowLine.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$AppointmentFlowResponseToJson(
  AppointmentFlowResponse instance,
) => <String, dynamic>{
  'appointment': instance.appointment.toJson(),
  'steps': instance.steps.map((e) => e.toJson()).toList(),
  'nextStepId': ?instance.nextStepId,
  'lines': instance.lines.map((e) => e.toJson()).toList(),
};
