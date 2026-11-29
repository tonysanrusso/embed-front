// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'availability_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AvailabilityResponse _$AvailabilityResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AvailabilityResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'currency',
      'totalAmount',
      'startsNow',
      'walkInMaxWaitMinutes',
      'depositRequired',
      'depositHoldHours',
      'lines',
      'slots',
      'clientBookings',
    ],
  );
  final val = AvailabilityResponse(
    currency: $checkedConvert('currency', (v) => v as String),
    totalAmount: $checkedConvert('totalAmount', (v) => v as num),
    startsNow: $checkedConvert('startsNow', (v) => v as bool),
    walkInMaxWaitMinutes: $checkedConvert(
      'walkInMaxWaitMinutes',
      (v) => (v as num).toInt(),
    ),
    depositRequired: $checkedConvert('depositRequired', (v) => v as num),
    depositHoldHours: $checkedConvert(
      'depositHoldHours',
      (v) => (v as num).toInt(),
    ),
    lines: $checkedConvert(
      'lines',
      (v) => (v as List<dynamic>)
          .map((e) => AvailabilityLineQuote.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    slots: $checkedConvert(
      'slots',
      (v) => (v as List<dynamic>)
          .map(
            (e) => AppointmentSlotResponse.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
    clientBookings: $checkedConvert(
      'clientBookings',
      (v) => (v as List<dynamic>)
          .map((e) => ClientBookingResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$AvailabilityResponseToJson(
  AvailabilityResponse instance,
) => <String, dynamic>{
  'currency': instance.currency,
  'totalAmount': instance.totalAmount,
  'startsNow': instance.startsNow,
  'walkInMaxWaitMinutes': instance.walkInMaxWaitMinutes,
  'depositRequired': instance.depositRequired,
  'depositHoldHours': instance.depositHoldHours,
  'lines': instance.lines.map((e) => e.toJson()).toList(),
  'slots': instance.slots.map((e) => e.toJson()).toList(),
  'clientBookings': instance.clientBookings.map((e) => e.toJson()).toList(),
};
