// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'health_questionnaire_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HealthQuestionnaireRequest _$HealthQuestionnaireRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('HealthQuestionnaireRequest', json, ($checkedConvert) {
  final val = HealthQuestionnaireRequest(
    noChanges: $checkedConvert('noChanges', (v) => v as bool? ?? false),
    answers: $checkedConvert(
      'answers',
      (v) =>
          (v as Map<String, dynamic>?)?.map((k, e) => MapEntry(k, e as String)),
    ),
    treatments: $checkedConvert(
      'treatments',
      (v) => (v as List<dynamic>?)
          ?.map((e) => TreatmentAnswers.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    signature: $checkedConvert('signature', (v) => v as String?),
    guardian: $checkedConvert(
      'guardian',
      (v) => v == null
          ? null
          : GuardianSignature.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$HealthQuestionnaireRequestToJson(
  HealthQuestionnaireRequest instance,
) => <String, dynamic>{
  'noChanges': ?instance.noChanges,
  'answers': ?instance.answers,
  'treatments': ?instance.treatments?.map((e) => e.toJson()).toList(),
  'signature': ?instance.signature,
  'guardian': ?instance.guardian?.toJson(),
};
