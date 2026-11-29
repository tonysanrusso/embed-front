// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_note_field.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SessionNoteField _$SessionNoteFieldFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SessionNoteField', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['label', 'type']);
      final val = SessionNoteField(
        label: $checkedConvert('label', (v) => v as String),
        type: $checkedConvert(
          'type',
          (v) => $enumDecode(_$NoteFieldTypeEnumMap, v),
        ),
        options: $checkedConvert(
          'options',
          (v) => (v as List<dynamic>?)?.map((e) => e as String).toList(),
        ),
        required_: $checkedConvert('required', (v) => v as bool? ?? false),
      );
      return val;
    }, fieldKeyMap: const {'required_': 'required'});

Map<String, dynamic> _$SessionNoteFieldToJson(SessionNoteField instance) =>
    <String, dynamic>{
      'label': instance.label,
      'type': _$NoteFieldTypeEnumMap[instance.type]!,
      'options': ?instance.options,
      'required': ?instance.required_,
    };

const _$NoteFieldTypeEnumMap = {
  NoteFieldType.TEXT: 'TEXT',
  NoteFieldType.NUMBER: 'NUMBER',
  NoteFieldType.SELECT: 'SELECT',
  NoteFieldType.PRODUCT_LOT: 'PRODUCT_LOT',
};
