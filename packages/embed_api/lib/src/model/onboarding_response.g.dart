// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'onboarding_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OnboardingResponse _$OnboardingResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('OnboardingResponse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['steps', 'completedPercent', 'readyToBook'],
      );
      final val = OnboardingResponse(
        steps: $checkedConvert(
          'steps',
          (v) => (v as List<dynamic>)
              .map(
                (e) =>
                    OnboardingStepResponse.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
        completedPercent: $checkedConvert(
          'completedPercent',
          (v) => (v as num).toInt(),
        ),
        readyToBook: $checkedConvert('readyToBook', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$OnboardingResponseToJson(OnboardingResponse instance) =>
    <String, dynamic>{
      'steps': instance.steps.map((e) => e.toJson()).toList(),
      'completedPercent': instance.completedPercent,
      'readyToBook': instance.readyToBook,
    };
