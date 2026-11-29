// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'flow_step.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FlowStep _$FlowStepFromJson(Map<String, dynamic> json) =>
    $checkedCreate('FlowStep', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['id', 'type', 'actor', 'status']);
      final val = FlowStep(
        id: $checkedConvert('id', (v) => v as String),
        lineId: $checkedConvert('lineId', (v) => v as String?),
        type: $checkedConvert(
          'type',
          (v) => $enumDecode(_$FlowStepTypeEnumMap, v),
        ),
        actor: $checkedConvert(
          'actor',
          (v) => $enumDecode(_$FlowStepActorEnumMap, v),
        ),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(_$FlowStepStatusEnumMap, v),
        ),
        skipReasonId: $checkedConvert('skipReasonId', (v) => v as String?),
        skipReasonText: $checkedConvert('skipReasonText', (v) => v as String?),
        resolvedBy: $checkedConvert('resolvedBy', (v) => v as String?),
        resolvedAt: $checkedConvert(
          'resolvedAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$FlowStepToJson(FlowStep instance) => <String, dynamic>{
  'id': instance.id,
  'lineId': ?instance.lineId,
  'type': _$FlowStepTypeEnumMap[instance.type]!,
  'actor': _$FlowStepActorEnumMap[instance.actor]!,
  'status': _$FlowStepStatusEnumMap[instance.status]!,
  'skipReasonId': ?instance.skipReasonId,
  'skipReasonText': ?instance.skipReasonText,
  'resolvedBy': ?instance.resolvedBy,
  'resolvedAt': ?instance.resolvedAt?.toIso8601String(),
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

const _$FlowStepActorEnumMap = {
  FlowStepActor.FRONT_DESK: 'FRONT_DESK',
  FlowStepActor.CLIENT: 'CLIENT',
  FlowStepActor.PROFESSIONAL: 'PROFESSIONAL',
};

const _$FlowStepStatusEnumMap = {
  FlowStepStatus.PENDING: 'PENDING',
  FlowStepStatus.DONE: 'DONE',
  FlowStepStatus.SKIPPED: 'SKIPPED',
};
