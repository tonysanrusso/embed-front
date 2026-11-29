// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_note_template_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SessionNoteTemplateRequest _$SessionNoteTemplateRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SessionNoteTemplateRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['name', 'fields']);
  final val = SessionNoteTemplateRequest(
    name: $checkedConvert('name', (v) => v as String),
    active: $checkedConvert('active', (v) => v as bool? ?? true),
    fields: $checkedConvert(
      'fields',
      (v) => (v as List<dynamic>)
          .map((e) => SessionNoteField.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$SessionNoteTemplateRequestToJson(
  SessionNoteTemplateRequest instance,
) => <String, dynamic>{
  'name': instance.name,
  'active': ?instance.active,
  'fields': instance.fields.map((e) => e.toJson()).toList(),
};
