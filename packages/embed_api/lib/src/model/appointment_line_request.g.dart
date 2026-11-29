// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'appointment_line_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppointmentLineRequest _$AppointmentLineRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AppointmentLineRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['serviceId', 'professionalId']);
  final val = AppointmentLineRequest(
    id: $checkedConvert('id', (v) => v as String?),
    serviceId: $checkedConvert('serviceId', (v) => v as String),
    variantId: $checkedConvert('variantId', (v) => v as String?),
    professionalId: $checkedConvert('professionalId', (v) => v as String),
    roomId: $checkedConvert('roomId', (v) => v as String?),
    startsAt: $checkedConvert(
      'startsAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
  );
  return val;
});

Map<String, dynamic> _$AppointmentLineRequestToJson(
  AppointmentLineRequest instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'serviceId': instance.serviceId,
  'variantId': ?instance.variantId,
  'professionalId': instance.professionalId,
  'roomId': ?instance.roomId,
  'startsAt': ?instance.startsAt?.toIso8601String(),
};
