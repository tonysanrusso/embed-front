// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'waitlist_booking_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WaitlistBookingRequest _$WaitlistBookingRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('WaitlistBookingRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['appointmentId']);
  final val = WaitlistBookingRequest(
    appointmentId: $checkedConvert('appointmentId', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$WaitlistBookingRequestToJson(
  WaitlistBookingRequest instance,
) => <String, dynamic>{'appointmentId': instance.appointmentId};
