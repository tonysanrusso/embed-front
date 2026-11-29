// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'closure_create_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClosureCreateRequest _$ClosureCreateRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ClosureCreateRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['startsOn', 'endsOn']);
  final val = ClosureCreateRequest(
    startsOn: $checkedConvert('startsOn', (v) => v as String),
    endsOn: $checkedConvert('endsOn', (v) => v as String),
    reason: $checkedConvert('reason', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$ClosureCreateRequestToJson(
  ClosureCreateRequest instance,
) => <String, dynamic>{
  'startsOn': instance.startsOn,
  'endsOn': instance.endsOn,
  'reason': ?instance.reason,
};
