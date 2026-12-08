// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'appointment_cancellation_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppointmentCancellationRequest _$AppointmentCancellationRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AppointmentCancellationRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['cause']);
  final val = AppointmentCancellationRequest(
    cause: $checkedConvert(
      'cause',
      (v) => $enumDecode(_$AppointmentCancellationCauseEnumMap, v),
    ),
    reason: $checkedConvert('reason', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$AppointmentCancellationRequestToJson(
  AppointmentCancellationRequest instance,
) => <String, dynamic>{
  'cause': _$AppointmentCancellationCauseEnumMap[instance.cause]!,
  'reason': ?instance.reason,
};

const _$AppointmentCancellationCauseEnumMap = {
  AppointmentCancellationCause.CLIENT: 'CLIENT',
  AppointmentCancellationCause.CENTER: 'CENTER',
};
