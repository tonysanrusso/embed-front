// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'line_not_performed_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LineNotPerformedRequest _$LineNotPerformedRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('LineNotPerformedRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['reason']);
  final val = LineNotPerformedRequest(
    reason: $checkedConvert('reason', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$LineNotPerformedRequestToJson(
  LineNotPerformedRequest instance,
) => <String, dynamic>{'reason': instance.reason};
