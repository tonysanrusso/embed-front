// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'skip_reason_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SkipReasonRequest _$SkipReasonRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SkipReasonRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['description']);
      final val = SkipReasonRequest(
        stepType: $checkedConvert(
          'stepType',
          (v) => $enumDecodeNullable(_$FlowStepTypeEnumMap, v),
        ),
        description: $checkedConvert('description', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$SkipReasonRequestToJson(SkipReasonRequest instance) =>
    <String, dynamic>{
      'stepType': ?_$FlowStepTypeEnumMap[instance.stepType],
      'description': instance.description,
    };

const _$FlowStepTypeEnumMap = {
  FlowStepType.REGISTRATION_DATA: 'REGISTRATION_DATA',
  FlowStepType.PRIVACY_POLICY: 'PRIVACY_POLICY',
  FlowStepType.PHOTO_AUTHORIZATION: 'PHOTO_AUTHORIZATION',
  FlowStepType.HEALTH_QUESTIONNAIRE: 'HEALTH_QUESTIONNAIRE',
  FlowStepType.CONSENT: 'CONSENT',
  FlowStepType.PHOTOS_BEFORE: 'PHOTOS_BEFORE',
  FlowStepType.SESSION_NOTES: 'SESSION_NOTES',
  FlowStepType.PHOTOS_AFTER: 'PHOTOS_AFTER',
};
