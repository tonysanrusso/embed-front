// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'questionnaire_answer.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

QuestionnaireAnswer _$QuestionnaireAnswerFromJson(Map<String, dynamic> json) =>
    $checkedCreate('QuestionnaireAnswer', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['questionId', 'question', 'answer', 'alert'],
      );
      final val = QuestionnaireAnswer(
        questionId: $checkedConvert('questionId', (v) => v as String),
        question: $checkedConvert('question', (v) => v as String),
        answer: $checkedConvert('answer', (v) => v as String),
        alert: $checkedConvert('alert', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$QuestionnaireAnswerToJson(
  QuestionnaireAnswer instance,
) => <String, dynamic>{
  'questionId': instance.questionId,
  'question': instance.question,
  'answer': instance.answer,
  'alert': instance.alert,
};
