// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'base_template_question.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BaseTemplateQuestion _$BaseTemplateQuestionFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('BaseTemplateQuestion', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['id', 'text', 'type']);
  final val = BaseTemplateQuestion(
    id: $checkedConvert('id', (v) => v as String),
    text: $checkedConvert('text', (v) => v as String),
    type: $checkedConvert(
      'type',
      (v) => $enumDecode(_$BaseTemplateQuestionTypeEnumEnumMap, v),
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

Map<String, dynamic> _$BaseTemplateQuestionToJson(
  BaseTemplateQuestion instance,
) => <String, dynamic>{
  'id': instance.id,
  'text': instance.text,
  'type': _$BaseTemplateQuestionTypeEnumEnumMap[instance.type]!,
  'options': ?instance.options,
  'alertOn': ?instance.alertOn,
  'required': ?instance.required_,
};

const _$BaseTemplateQuestionTypeEnumEnumMap = {
  BaseTemplateQuestionTypeEnum.YES_NO: 'YES_NO',
  BaseTemplateQuestionTypeEnum.CHOICE: 'CHOICE',
  BaseTemplateQuestionTypeEnum.TEXT: 'TEXT',
};
