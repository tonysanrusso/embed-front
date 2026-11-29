// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'offline_action_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OfflineActionRequest _$OfflineActionRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('OfflineActionRequest', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'type', 'appointmentId', 'occurredAt'],
  );
  final val = OfflineActionRequest(
    id: $checkedConvert('id', (v) => v as String),
    type: $checkedConvert(
      'type',
      (v) => $enumDecode(_$OfflineActionTypeEnumMap, v),
    ),
    appointmentId: $checkedConvert('appointmentId', (v) => v as String),
    lineId: $checkedConvert('lineId', (v) => v as String?),
    occurredAt: $checkedConvert(
      'occurredAt',
      (v) => DateTime.parse(v as String),
    ),
    pin: $checkedConvert('pin', (v) => v as String?),
    alertsAcknowledged: $checkedConvert(
      'alertsAcknowledged',
      (v) => v as bool? ?? false,
    ),
  );
  return val;
});

Map<String, dynamic> _$OfflineActionRequestToJson(
  OfflineActionRequest instance,
) => <String, dynamic>{
  'id': instance.id,
  'type': _$OfflineActionTypeEnumMap[instance.type]!,
  'appointmentId': instance.appointmentId,
  'lineId': ?instance.lineId,
  'occurredAt': instance.occurredAt.toIso8601String(),
  'pin': ?instance.pin,
  'alertsAcknowledged': ?instance.alertsAcknowledged,
};

const _$OfflineActionTypeEnumMap = {
  OfflineActionType.ARRIVED: 'ARRIVED',
  OfflineActionType.LINE_STARTED: 'LINE_STARTED',
  OfflineActionType.LINE_FINISHED: 'LINE_FINISHED',
};
