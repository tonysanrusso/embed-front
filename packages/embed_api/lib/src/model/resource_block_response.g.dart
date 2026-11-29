// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'resource_block_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ResourceBlockResponse _$ResourceBlockResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ResourceBlockResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'resourceType',
      'resourceId',
      'startsAt',
      'endsAt',
    ],
  );
  final val = ResourceBlockResponse(
    id: $checkedConvert('id', (v) => v as String),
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

Map<String, dynamic> _$ResourceBlockResponseToJson(
  ResourceBlockResponse instance,
) => <String, dynamic>{
  'id': instance.id,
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
