// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'treatment_questions.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TreatmentQuestions _$TreatmentQuestionsFromJson(Map<String, dynamic> json) =>
    $checkedCreate('TreatmentQuestions', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['lineId', 'serviceName', 'questions'],
      );
      final val = TreatmentQuestions(
        lineId: $checkedConvert('lineId', (v) => v as String),
        serviceName: $checkedConvert('serviceName', (v) => v as String),
        questions: $checkedConvert(
          'questions',
          (v) => (v as List<dynamic>)
              .map((e) => TemplateQuestion.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$TreatmentQuestionsToJson(TreatmentQuestions instance) =>
    <String, dynamic>{
      'lineId': instance.lineId,
      'serviceName': instance.serviceName,
      'questions': instance.questions.map((e) => e.toJson()).toList(),
    };
