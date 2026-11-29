// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recurring_appointment_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RecurringAppointmentResponse _$RecurringAppointmentResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('RecurringAppointmentResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['seriesId', 'booked', 'skipped']);
  final val = RecurringAppointmentResponse(
    seriesId: $checkedConvert('seriesId', (v) => v as String),
    booked: $checkedConvert(
      'booked',
      (v) => (v as List<dynamic>)
          .map((e) => AppointmentResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    skipped: $checkedConvert(
      'skipped',
      (v) => (v as List<dynamic>)
          .map((e) => SkippedOccurrence.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$RecurringAppointmentResponseToJson(
  RecurringAppointmentResponse instance,
) => <String, dynamic>{
  'seriesId': instance.seriesId,
  'booked': instance.booked.map((e) => e.toJson()).toList(),
  'skipped': instance.skipped.map((e) => e.toJson()).toList(),
};
