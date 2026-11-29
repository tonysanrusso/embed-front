// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_note_value.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SessionNoteValue _$SessionNoteValueFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SessionNoteValue', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['label']);
      final val = SessionNoteValue(
        label: $checkedConvert('label', (v) => v as String),
        type: $checkedConvert(
          'type',
          (v) => $enumDecodeNullable(_$NoteFieldTypeEnumMap, v),
        ),
        value: $checkedConvert('value', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$SessionNoteValueToJson(SessionNoteValue instance) =>
    <String, dynamic>{
      'label': instance.label,
      'type': ?_$NoteFieldTypeEnumMap[instance.type],
      'value': ?instance.value,
    };

const _$NoteFieldTypeEnumMap = {
  NoteFieldType.TEXT: 'TEXT',
  NoteFieldType.NUMBER: 'NUMBER',
  NoteFieldType.SELECT: 'SELECT',
  NoteFieldType.PRODUCT_LOT: 'PRODUCT_LOT',
};
