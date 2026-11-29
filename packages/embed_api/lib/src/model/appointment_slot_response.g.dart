// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'appointment_slot_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppointmentSlotResponse _$AppointmentSlotResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AppointmentSlotResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['startsAt', 'endsAt', 'lines']);
  final val = AppointmentSlotResponse(
    startsAt: $checkedConvert('startsAt', (v) => DateTime.parse(v as String)),
    endsAt: $checkedConvert('endsAt', (v) => DateTime.parse(v as String)),
    lines: $checkedConvert(
      'lines',
      (v) => (v as List<dynamic>)
          .map((e) => SlotResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$AppointmentSlotResponseToJson(
  AppointmentSlotResponse instance,
) => <String, dynamic>{
  'startsAt': instance.startsAt.toIso8601String(),
  'endsAt': instance.endsAt.toIso8601String(),
  'lines': instance.lines.map((e) => e.toJson()).toList(),
};
