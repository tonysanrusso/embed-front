// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'template_question.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TemplateQuestion _$TemplateQuestionFromJson(Map<String, dynamic> json) =>
    $checkedCreate('TemplateQuestion', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['id', 'text', 'type']);
      final val = TemplateQuestion(
        id: $checkedConvert('id', (v) => v as String),
        text: $checkedConvert('text', (v) => v as String),
        type: $checkedConvert(
          'type',
          (v) => $enumDecode(_$QuestionTypeEnumMap, v),
        ),
        options: $checkedConvert(
          'options',
          (v) => (v as List<dynamic>?)?.map((e) => e as String).toList(),
        ),
        alertOn: $checkedConvert(
          'alertOn',
          (v) => (v as List<dynamic>?)?.map((e) => e as String).toList(),
        ),
        required_: $checkedConvert('required', (v) => v as bool? ?? false),
      );
      return val;
    }, fieldKeyMap: const {'required_': 'required'});

Map<String, dynamic> _$TemplateQuestionToJson(TemplateQuestion instance) =>
    <String, dynamic>{
      'id': instance.id,
      'text': instance.text,
      'type': _$QuestionTypeEnumMap[instance.type]!,
      'options': ?instance.options,
      'alertOn': ?instance.alertOn,
      'required': ?instance.required_,
    };

const _$QuestionTypeEnumMap = {
  QuestionType.YES_NO: 'YES_NO',
  QuestionType.CHOICE: 'CHOICE',
  QuestionType.TEXT: 'TEXT',
};
