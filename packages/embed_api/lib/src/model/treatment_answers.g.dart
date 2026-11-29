// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'treatment_answers.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TreatmentAnswers _$TreatmentAnswersFromJson(Map<String, dynamic> json) =>
    $checkedCreate('TreatmentAnswers', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['lineId', 'answers']);
      final val = TreatmentAnswers(
        lineId: $checkedConvert('lineId', (v) => v as String),
        answers: $checkedConvert(
          'answers',
          (v) => Map<String, String>.from(v as Map),
        ),
      );
      return val;
    });

Map<String, dynamic> _$TreatmentAnswersToJson(TreatmentAnswers instance) =>
    <String, dynamic>{'lineId': instance.lineId, 'answers': instance.answers};
