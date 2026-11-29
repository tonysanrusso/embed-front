// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'template_content.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TemplateContent _$TemplateContentFromJson(Map<String, dynamic> json) =>
    $checkedCreate('TemplateContent', json, ($checkedConvert) {
      final val = TemplateContent(
        body: $checkedConvert('body', (v) => v as String?),
        questions: $checkedConvert(
          'questions',
          (v) => (v as List<dynamic>?)
              ?.map((e) => TemplateQuestion.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$TemplateContentToJson(TemplateContent instance) =>
    <String, dynamic>{
      'body': ?instance.body,
      'questions': ?instance.questions?.map((e) => e.toJson()).toList(),
    };
