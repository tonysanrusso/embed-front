// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_booking_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClientBookingResponse _$ClientBookingResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ClientBookingResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['startsAt', 'endsAt', 'professionalIds'],
  );
  final val = ClientBookingResponse(
    startsAt: $checkedConvert('startsAt', (v) => DateTime.parse(v as String)),
    endsAt: $checkedConvert('endsAt', (v) => DateTime.parse(v as String)),
    professionalIds: $checkedConvert(
      'professionalIds',
      (v) => (v as List<dynamic>).map((e) => e as String).toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$ClientBookingResponseToJson(
  ClientBookingResponse instance,
) => <String, dynamic>{
  'startsAt': instance.startsAt.toIso8601String(),
  'endsAt': instance.endsAt.toIso8601String(),
  'professionalIds': instance.professionalIds,
};
