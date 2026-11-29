// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'incident_justification_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

IncidentJustificationRequest _$IncidentJustificationRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('IncidentJustificationRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['reason']);
  final val = IncidentJustificationRequest(
    reason: $checkedConvert('reason', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$IncidentJustificationRequestToJson(
  IncidentJustificationRequest instance,
) => <String, dynamic>{'reason': instance.reason};
