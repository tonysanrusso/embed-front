// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'activity_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ActivityResponse _$ActivityResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ActivityResponse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['id', 'occurredAt', 'actorType', 'action'],
      );
      final val = ActivityResponse(
        id: $checkedConvert('id', (v) => v as String),
        occurredAt: $checkedConvert(
          'occurredAt',
          (v) => DateTime.parse(v as String),
        ),
        actorType: $checkedConvert(
          'actorType',
          (v) => $enumDecode(_$ActivityActorEnumMap, v),
        ),
        actorId: $checkedConvert('actorId', (v) => v as String?),
        actorName: $checkedConvert('actorName', (v) => v as String?),
        subject: $checkedConvert('subject', (v) => v as String?),
        action: $checkedConvert('action', (v) => v as String),
        entityType: $checkedConvert('entityType', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$ActivityResponseToJson(ActivityResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'occurredAt': instance.occurredAt.toIso8601String(),
      'actorType': _$ActivityActorEnumMap[instance.actorType]!,
      'actorId': ?instance.actorId,
      'actorName': ?instance.actorName,
      'subject': ?instance.subject,
      'action': instance.action,
      'entityType': ?instance.entityType,
    };

const _$ActivityActorEnumMap = {
  ActivityActor.EMPLOYEE: 'EMPLOYEE',
  ActivityActor.PLATFORM_USER: 'PLATFORM_USER',
  ActivityActor.SYSTEM: 'SYSTEM',
};
