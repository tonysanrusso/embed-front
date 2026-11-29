// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pending_note_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PendingNoteResponse _$PendingNoteResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PendingNoteResponse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'appointmentId',
          'lineId',
          'serviceId',
          'date',
          'startsAt',
        ],
      );
      final val = PendingNoteResponse(
        appointmentId: $checkedConvert('appointmentId', (v) => v as String),
        lineId: $checkedConvert('lineId', (v) => v as String),
        serviceId: $checkedConvert('serviceId', (v) => v as String),
        date: $checkedConvert('date', (v) => v as String),
        startsAt: $checkedConvert(
          'startsAt',
          (v) => DateTime.parse(v as String),
        ),
        clientName: $checkedConvert('clientName', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$PendingNoteResponseToJson(
  PendingNoteResponse instance,
) => <String, dynamic>{
  'appointmentId': instance.appointmentId,
  'lineId': instance.lineId,
  'serviceId': instance.serviceId,
  'date': instance.date,
  'startsAt': instance.startsAt.toIso8601String(),
  'clientName': ?instance.clientName,
};
