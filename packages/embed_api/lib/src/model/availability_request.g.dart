// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'availability_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AvailabilityRequest _$AvailabilityRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AvailabilityRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['date', 'lines']);
      final val = AvailabilityRequest(
        date: $checkedConvert('date', (v) => v as String),
        clientId: $checkedConvert('clientId', (v) => v as String?),
        appointmentId: $checkedConvert('appointmentId', (v) => v as String?),
        fromNow: $checkedConvert('fromNow', (v) => v as bool? ?? false),
        lines: $checkedConvert(
          'lines',
          (v) => (v as List<dynamic>)
              .map(
                (e) =>
                    AvailabilityLineRequest.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AvailabilityRequestToJson(
  AvailabilityRequest instance,
) => <String, dynamic>{
  'date': instance.date,
  'clientId': ?instance.clientId,
  'appointmentId': ?instance.appointmentId,
  'fromNow': ?instance.fromNow,
  'lines': instance.lines.map((e) => e.toJson()).toList(),
};
