// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recurring_appointment_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RecurringAppointmentRequest _$RecurringAppointmentRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('RecurringAppointmentRequest', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['clientId', 'lines', 'everyWeeks', 'occurrences'],
  );
  final val = RecurringAppointmentRequest(
    clientId: $checkedConvert('clientId', (v) => v as String),
    notes: $checkedConvert('notes', (v) => v as String?),
    lines: $checkedConvert(
      'lines',
      (v) => (v as List<dynamic>)
          .map(
            (e) => AppointmentLineRequest.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
    everyWeeks: $checkedConvert('everyWeeks', (v) => (v as num).toInt()),
    occurrences: $checkedConvert('occurrences', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$RecurringAppointmentRequestToJson(
  RecurringAppointmentRequest instance,
) => <String, dynamic>{
  'clientId': instance.clientId,
  'notes': ?instance.notes,
  'lines': instance.lines.map((e) => e.toJson()).toList(),
  'everyWeeks': instance.everyWeeks,
  'occurrences': instance.occurrences,
};
