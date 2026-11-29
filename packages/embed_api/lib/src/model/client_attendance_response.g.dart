// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_attendance_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClientAttendanceResponse _$ClientAttendanceResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ClientAttendanceResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['total', 'recent', 'depositRequired', 'incidents'],
  );
  final val = ClientAttendanceResponse(
    total: $checkedConvert('total', (v) => (v as num).toInt()),
    recent: $checkedConvert('recent', (v) => (v as num).toInt()),
    depositRequired: $checkedConvert('depositRequired', (v) => v as bool),
    incidents: $checkedConvert(
      'incidents',
      (v) => (v as List<dynamic>)
          .map(
            (e) =>
                AttendanceIncidentResponse.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$ClientAttendanceResponseToJson(
  ClientAttendanceResponse instance,
) => <String, dynamic>{
  'total': instance.total,
  'recent': instance.recent,
  'depositRequired': instance.depositRequired,
  'incidents': instance.incidents.map((e) => e.toJson()).toList(),
};
