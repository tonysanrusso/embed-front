// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'line_start_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LineStartRequest _$LineStartRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('LineStartRequest', json, ($checkedConvert) {
      final val = LineStartRequest(
        alertsAcknowledged: $checkedConvert(
          'alertsAcknowledged',
          (v) => v as bool? ?? false,
        ),
        pin: $checkedConvert('pin', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$LineStartRequestToJson(LineStartRequest instance) =>
    <String, dynamic>{
      'alertsAcknowledged': ?instance.alertsAcknowledged,
      'pin': ?instance.pin,
    };
