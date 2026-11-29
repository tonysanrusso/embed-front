// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'appointment_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppointmentRequest _$AppointmentRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AppointmentRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['lines']);
      final val = AppointmentRequest(
        clientId: $checkedConvert('clientId', (v) => v as String?),
        notes: $checkedConvert('notes', (v) => v as String?),
        lines: $checkedConvert(
          'lines',
          (v) => (v as List<dynamic>)
              .map(
                (e) =>
                    AppointmentLineRequest.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AppointmentRequestToJson(AppointmentRequest instance) =>
    <String, dynamic>{
      'clientId': ?instance.clientId,
      'notes': ?instance.notes,
      'lines': instance.lines.map((e) => e.toJson()).toList(),
    };
