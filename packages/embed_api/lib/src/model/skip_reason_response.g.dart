// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'skip_reason_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SkipReasonResponse _$SkipReasonResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SkipReasonResponse', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['id', 'description', 'active']);
      final val = SkipReasonResponse(
        id: $checkedConvert('id', (v) => v as String),
        stepType: $checkedConvert(
          'stepType',
          (v) => $enumDecodeNullable(_$FlowStepTypeEnumMap, v),
        ),
        description: $checkedConvert('description', (v) => v as String),
        active: $checkedConvert('active', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$SkipReasonResponseToJson(SkipReasonResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'stepType': ?_$FlowStepTypeEnumMap[instance.stepType],
      'description': instance.description,
      'active': instance.active,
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
