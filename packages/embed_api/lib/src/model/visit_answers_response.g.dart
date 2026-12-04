// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'visit_answers_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VisitAnswersResponse _$VisitAnswersResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('VisitAnswersResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['appointmentId', 'kind', 'answeredAt', 'answers'],
  );
  final val = VisitAnswersResponse(
    appointmentId: $checkedConvert('appointmentId', (v) => v as String),
    lineId: $checkedConvert('lineId', (v) => v as String?),
    kind: $checkedConvert(
      'kind',
      (v) => $enumDecode(_$QuestionnaireAnswersKindEnumMap, v),
    ),
    answeredAt: $checkedConvert(
      'answeredAt',
      (v) => DateTime.parse(v as String),
    ),
    answers: $checkedConvert(
      'answers',
      (v) => (v as List<dynamic>)
          .map((e) => QuestionnaireAnswer.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$VisitAnswersResponseToJson(
  VisitAnswersResponse instance,
) => <String, dynamic>{
  'appointmentId': instance.appointmentId,
  'lineId': ?instance.lineId,
  'kind': _$QuestionnaireAnswersKindEnumMap[instance.kind]!,
  'answeredAt': instance.answeredAt.toIso8601String(),
  'answers': instance.answers.map((e) => e.toJson()).toList(),
};

const _$QuestionnaireAnswersKindEnumMap = {
  QuestionnaireAnswersKind.FULL: 'FULL',
  QuestionnaireAnswersKind.NO_CHANGE: 'NO_CHANGE',
  QuestionnaireAnswersKind.TREATMENT: 'TREATMENT',
};
