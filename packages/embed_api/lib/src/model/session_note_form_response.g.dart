// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_note_form_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SessionNoteFormResponse _$SessionNoteFormResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SessionNoteFormResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['fields']);
  final val = SessionNoteFormResponse(
    templateId: $checkedConvert('templateId', (v) => v as String?),
    fields: $checkedConvert(
      'fields',
      (v) => (v as List<dynamic>)
          .map((e) => SessionNoteField.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    note: $checkedConvert(
      'note',
      (v) => v == null
          ? null
          : SessionNoteResponse.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$SessionNoteFormResponseToJson(
  SessionNoteFormResponse instance,
) => <String, dynamic>{
  'templateId': ?instance.templateId,
  'fields': instance.fields.map((e) => e.toJson()).toList(),
  'note': ?instance.note?.toJson(),
};
