// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'onboarding_step_mark_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OnboardingStepMarkRequest _$OnboardingStepMarkRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('OnboardingStepMarkRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['status']);
  final val = OnboardingStepMarkRequest(
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(_$OnboardingStepStatusEnumMap, v),
    ),
  );
  return val;
});

Map<String, dynamic> _$OnboardingStepMarkRequestToJson(
  OnboardingStepMarkRequest instance,
) => <String, dynamic>{
  'status': _$OnboardingStepStatusEnumMap[instance.status]!,
};

const _$OnboardingStepStatusEnumMap = {
  OnboardingStepStatus.PENDING: 'PENDING',
  OnboardingStepStatus.DONE: 'DONE',
  OnboardingStepStatus.SKIPPED: 'SKIPPED',
};
