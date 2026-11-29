// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'base_template_content.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BaseTemplateContent _$BaseTemplateContentFromJson(Map<String, dynamic> json) =>
    $checkedCreate('BaseTemplateContent', json, ($checkedConvert) {
      final val = BaseTemplateContent(
        body: $checkedConvert('body', (v) => v as String?),
        questions: $checkedConvert(
          'questions',
          (v) => (v as List<dynamic>?)
              ?.map(
                (e) => BaseTemplateQuestion.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$BaseTemplateContentToJson(
  BaseTemplateContent instance,
) => <String, dynamic>{
  'body': ?instance.body,
  'questions': ?instance.questions?.map((e) => e.toJson()).toList(),
};
