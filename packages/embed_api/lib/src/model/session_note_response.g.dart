// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_note_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SessionNoteResponse _$SessionNoteResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SessionNoteResponse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['id', 'clientId', 'lineId', 'complete', 'values'],
      );
      final val = SessionNoteResponse(
        id: $checkedConvert('id', (v) => v as String),
        clientId: $checkedConvert('clientId', (v) => v as String),
        lineId: $checkedConvert('lineId', (v) => v as String),
        serviceName: $checkedConvert('serviceName', (v) => v as String?),
        complete: $checkedConvert('complete', (v) => v as bool),
        templateId: $checkedConvert('templateId', (v) => v as String?),
        values: $checkedConvert(
          'values',
          (v) => (v as List<dynamic>)
              .map((e) => SessionNoteValue.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        freeText: $checkedConvert('freeText', (v) => v as String?),
        completedBy: $checkedConvert('completedBy', (v) => v as String?),
        completedAt: $checkedConvert(
          'completedAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        updatedAt: $checkedConvert(
          'updatedAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$SessionNoteResponseToJson(
  SessionNoteResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'clientId': instance.clientId,
  'lineId': instance.lineId,
  'serviceName': ?instance.serviceName,
  'complete': instance.complete,
  'templateId': ?instance.templateId,
  'values': instance.values.map((e) => e.toJson()).toList(),
  'freeText': ?instance.freeText,
  'completedBy': ?instance.completedBy,
  'completedAt': ?instance.completedAt?.toIso8601String(),
  'updatedAt': ?instance.updatedAt?.toIso8601String(),
};
