// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'resource_block_create_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ResourceBlockCreateRequest _$ResourceBlockCreateRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ResourceBlockCreateRequest', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['resourceType', 'resourceId', 'startsAt', 'endsAt'],
  );
  final val = ResourceBlockCreateRequest(
    resourceType: $checkedConvert(
      'resourceType',
      (v) => $enumDecode(_$ResourceTypeEnumMap, v),
    ),
    resourceId: $checkedConvert('resourceId', (v) => v as String),
    startsAt: $checkedConvert('startsAt', (v) => DateTime.parse(v as String)),
    endsAt: $checkedConvert('endsAt', (v) => DateTime.parse(v as String)),
    reason: $checkedConvert('reason', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$ResourceBlockCreateRequestToJson(
  ResourceBlockCreateRequest instance,
) => <String, dynamic>{
  'resourceType': _$ResourceTypeEnumMap[instance.resourceType]!,
  'resourceId': instance.resourceId,
  'startsAt': instance.startsAt.toIso8601String(),
  'endsAt': instance.endsAt.toIso8601String(),
  'reason': ?instance.reason,
};

const _$ResourceTypeEnumMap = {
  ResourceType.ROOM: 'ROOM',
  ResourceType.EQUIPMENT: 'EQUIPMENT',
};
