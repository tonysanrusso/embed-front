// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'clinical_questionnaire.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClinicalQuestionnaire _$ClinicalQuestionnaireFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ClinicalQuestionnaire', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['state', 'answers']);
  final val = ClinicalQuestionnaire(
    state: $checkedConvert(
      'state',
      (v) => $enumDecode(_$QuestionnaireStateEnumMap, v),
    ),
    answeredAt: $checkedConvert(
      'answeredAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    validUntil: $checkedConvert('validUntil', (v) => v as String?),
    answers: $checkedConvert(
      'answers',
      (v) => (v as List<dynamic>)
          .map((e) => QuestionnaireAnswer.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$ClinicalQuestionnaireToJson(
  ClinicalQuestionnaire instance,
) => <String, dynamic>{
  'state': _$QuestionnaireStateEnumMap[instance.state]!,
  'answeredAt': ?instance.answeredAt?.toIso8601String(),
  'validUntil': ?instance.validUntil,
  'answers': instance.answers.map((e) => e.toJson()).toList(),
};

const _$QuestionnaireStateEnumMap = {
  QuestionnaireState.MISSING: 'MISSING',
  QuestionnaireState.VALID: 'VALID',
  QuestionnaireState.EXPIRED: 'EXPIRED',
};
