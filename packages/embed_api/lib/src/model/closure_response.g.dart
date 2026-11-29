// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'closure_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClosureResponse _$ClosureResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ClosureResponse', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['id', 'startsOn', 'endsOn']);
      final val = ClosureResponse(
        id: $checkedConvert('id', (v) => v as String),
        startsOn: $checkedConvert('startsOn', (v) => v as String),
        endsOn: $checkedConvert('endsOn', (v) => v as String),
        reason: $checkedConvert('reason', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$ClosureResponseToJson(ClosureResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'startsOn': instance.startsOn,
      'endsOn': instance.endsOn,
      'reason': ?instance.reason,
    };
