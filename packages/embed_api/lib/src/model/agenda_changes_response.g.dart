// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'agenda_changes_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AgendaChangesResponse _$AgendaChangesResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AgendaChangesResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['cursor', 'appointmentIds']);
  final val = AgendaChangesResponse(
    cursor: $checkedConvert('cursor', (v) => DateTime.parse(v as String)),
    appointmentIds: $checkedConvert(
      'appointmentIds',
      (v) => (v as List<dynamic>).map((e) => e as String).toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$AgendaChangesResponseToJson(
  AgendaChangesResponse instance,
) => <String, dynamic>{
  'cursor': instance.cursor.toIso8601String(),
  'appointmentIds': instance.appointmentIds,
};
