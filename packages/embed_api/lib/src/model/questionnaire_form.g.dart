// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'questionnaire_form.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

QuestionnaireForm _$QuestionnaireFormFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('QuestionnaireForm', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['mode', 'questions', 'previousAnswers', 'treatments'],
  );
  final val = QuestionnaireForm(
    mode: $checkedConvert(
      'mode',
      (v) => $enumDecode(_$QuestionnaireModeEnumMap, v),
    ),
    introduction: $checkedConvert('introduction', (v) => v as String?),
    questions: $checkedConvert(
      'questions',
      (v) => (v as List<dynamic>)
          .map((e) => TemplateQuestion.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    previousAnswers: $checkedConvert(
      'previousAnswers',
      (v) => Map<String, String>.from(v as Map),
    ),
    treatments: $checkedConvert(
      'treatments',
      (v) => (v as List<dynamic>)
          .map((e) => TreatmentQuestions.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$QuestionnaireFormToJson(QuestionnaireForm instance) =>
    <String, dynamic>{
      'mode': _$QuestionnaireModeEnumMap[instance.mode]!,
      'introduction': ?instance.introduction,
      'questions': instance.questions.map((e) => e.toJson()).toList(),
      'previousAnswers': instance.previousAnswers,
      'treatments': instance.treatments.map((e) => e.toJson()).toList(),
    };

const _$QuestionnaireModeEnumMap = {
  QuestionnaireMode.FULL: 'FULL',
  QuestionnaireMode.CONFIRM: 'CONFIRM',
};
