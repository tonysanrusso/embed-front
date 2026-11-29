// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'clinical_rules.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClinicalRules _$ClinicalRulesFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ClinicalRules', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['questionnaireValidityMonths']);
      final val = ClinicalRules(
        questionnaireValidityMonths: $checkedConvert(
          'questionnaireValidityMonths',
          (v) => (v as num).toInt(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ClinicalRulesToJson(ClinicalRules instance) =>
    <String, dynamic>{
      'questionnaireValidityMonths': instance.questionnaireValidityMonths,
    };
