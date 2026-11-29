// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'onboarding_step_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OnboardingStepResponse _$OnboardingStepResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('OnboardingStepResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['step', 'status', 'minimum', 'derived', 'skippable'],
  );
  final val = OnboardingStepResponse(
    step: $checkedConvert(
      'step',
      (v) => $enumDecode(_$OnboardingStepEnumMap, v),
    ),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(_$OnboardingStepStatusEnumMap, v),
    ),
    minimum: $checkedConvert('minimum', (v) => v as bool),
    derived: $checkedConvert('derived', (v) => v as bool),
    skippable: $checkedConvert('skippable', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$OnboardingStepResponseToJson(
  OnboardingStepResponse instance,
) => <String, dynamic>{
  'step': _$OnboardingStepEnumMap[instance.step]!,
  'status': _$OnboardingStepStatusEnumMap[instance.status]!,
  'minimum': instance.minimum,
  'derived': instance.derived,
  'skippable': instance.skippable,
};

const _$OnboardingStepEnumMap = {
  OnboardingStep.BUSINESS_DATA: 'BUSINESS_DATA',
  OnboardingStep.CENTER_TYPE: 'CENTER_TYPE',
  OnboardingStep.OPENING_HOURS: 'OPENING_HOURS',
  OnboardingStep.RESOURCES: 'RESOURCES',
  OnboardingStep.CATALOG: 'CATALOG',
  OnboardingStep.TEAM: 'TEAM',
  OnboardingStep.DOCUMENTS: 'DOCUMENTS',
  OnboardingStep.CASH: 'CASH',
  OnboardingStep.PRIVACY_POLICY: 'PRIVACY_POLICY',
};

const _$OnboardingStepStatusEnumMap = {
  OnboardingStepStatus.PENDING: 'PENDING',
  OnboardingStepStatus.DONE: 'DONE',
  OnboardingStepStatus.SKIPPED: 'SKIPPED',
};
