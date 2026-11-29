// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reminder_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReminderResponse _$ReminderResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ReminderResponse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'appointmentId',
          'clientId',
          'clientName',
          'phone',
          'startsAt',
          'services',
          'confirmed',
          'body',
          'whatsappUrl',
          'sent',
        ],
      );
      final val = ReminderResponse(
        appointmentId: $checkedConvert('appointmentId', (v) => v as String),
        clientId: $checkedConvert('clientId', (v) => v as String),
        clientName: $checkedConvert('clientName', (v) => v as String),
        phone: $checkedConvert('phone', (v) => v as String),
        startsAt: $checkedConvert(
          'startsAt',
          (v) => DateTime.parse(v as String),
        ),
        services: $checkedConvert(
          'services',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
        confirmed: $checkedConvert('confirmed', (v) => v as bool),
        body: $checkedConvert('body', (v) => v as String),
        whatsappUrl: $checkedConvert('whatsappUrl', (v) => v as String),
        sent: $checkedConvert('sent', (v) => v as bool),
        sentAt: $checkedConvert(
          'sentAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        sentBy: $checkedConvert('sentBy', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$ReminderResponseToJson(ReminderResponse instance) =>
    <String, dynamic>{
      'appointmentId': instance.appointmentId,
      'clientId': instance.clientId,
      'clientName': instance.clientName,
      'phone': instance.phone,
      'startsAt': instance.startsAt.toIso8601String(),
      'services': instance.services,
      'confirmed': instance.confirmed,
      'body': instance.body,
      'whatsappUrl': instance.whatsappUrl,
      'sent': instance.sent,
      'sentAt': ?instance.sentAt?.toIso8601String(),
      'sentBy': ?instance.sentBy,
    };
