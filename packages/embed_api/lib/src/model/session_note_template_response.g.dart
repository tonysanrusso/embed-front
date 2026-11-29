// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_note_template_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SessionNoteTemplateResponse _$SessionNoteTemplateResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SessionNoteTemplateResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['id', 'name', 'active', 'fields']);
  final val = SessionNoteTemplateResponse(
    id: $checkedConvert('id', (v) => v as String),
    name: $checkedConvert('name', (v) => v as String),
    active: $checkedConvert('active', (v) => v as bool),
    fields: $checkedConvert(
      'fields',
      (v) => (v as List<dynamic>)
          .map((e) => SessionNoteField.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$SessionNoteTemplateResponseToJson(
  SessionNoteTemplateResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'active': instance.active,
  'fields': instance.fields.map((e) => e.toJson()).toList(),
};
