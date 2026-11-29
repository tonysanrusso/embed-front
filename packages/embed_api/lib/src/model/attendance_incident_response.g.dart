// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_incident_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AttendanceIncidentResponse _$AttendanceIncidentResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AttendanceIncidentResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'appointmentId',
      'type',
      'occurredAt',
      'justified',
    ],
  );
  final val = AttendanceIncidentResponse(
    id: $checkedConvert('id', (v) => v as String),
    appointmentId: $checkedConvert('appointmentId', (v) => v as String),
    type: $checkedConvert(
      'type',
      (v) => $enumDecode(_$AttendanceIncidentTypeEnumMap, v),
    ),
    occurredAt: $checkedConvert(
      'occurredAt',
      (v) => DateTime.parse(v as String),
    ),
    justified: $checkedConvert('justified', (v) => v as bool),
    justifiedBy: $checkedConvert('justifiedBy', (v) => v as String?),
    justifiedAt: $checkedConvert(
      'justifiedAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    justificationReason: $checkedConvert(
      'justificationReason',
      (v) => v as String?,
    ),
  );
  return val;
});

Map<String, dynamic> _$AttendanceIncidentResponseToJson(
  AttendanceIncidentResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'appointmentId': instance.appointmentId,
  'type': _$AttendanceIncidentTypeEnumMap[instance.type]!,
  'occurredAt': instance.occurredAt.toIso8601String(),
  'justified': instance.justified,
  'justifiedBy': ?instance.justifiedBy,
  'justifiedAt': ?instance.justifiedAt?.toIso8601String(),
  'justificationReason': ?instance.justificationReason,
};

const _$AttendanceIncidentTypeEnumMap = {
  AttendanceIncidentType.NO_SHOW: 'NO_SHOW',
  AttendanceIncidentType.LATE_CANCELLATION: 'LATE_CANCELLATION',
};
