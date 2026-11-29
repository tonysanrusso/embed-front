// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'clinical_summary_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClinicalSummaryResponse _$ClinicalSummaryResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ClinicalSummaryResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['clientId', 'questionnaire', 'hasAlerts'],
  );
  final val = ClinicalSummaryResponse(
    clientId: $checkedConvert('clientId', (v) => v as String),
    questionnaire: $checkedConvert(
      'questionnaire',
      (v) => $enumDecode(_$QuestionnaireStateEnumMap, v),
    ),
    hasAlerts: $checkedConvert('hasAlerts', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$ClinicalSummaryResponseToJson(
  ClinicalSummaryResponse instance,
) => <String, dynamic>{
  'clientId': instance.clientId,
  'questionnaire': _$QuestionnaireStateEnumMap[instance.questionnaire]!,
  'hasAlerts': instance.hasAlerts,
};

const _$QuestionnaireStateEnumMap = {
  QuestionnaireState.MISSING: 'MISSING',
  QuestionnaireState.VALID: 'VALID',
  QuestionnaireState.EXPIRED: 'EXPIRED',
};
