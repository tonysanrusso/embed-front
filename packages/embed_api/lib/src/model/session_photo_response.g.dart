// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_photo_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SessionPhotoResponse _$SessionPhotoResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SessionPhotoResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'clientId',
      'appointmentId',
      'lineId',
      'moment',
      'contentType',
      'takenAt',
      'takenBy',
    ],
  );
  final val = SessionPhotoResponse(
    id: $checkedConvert('id', (v) => v as String),
    clientId: $checkedConvert('clientId', (v) => v as String),
    appointmentId: $checkedConvert('appointmentId', (v) => v as String),
    lineId: $checkedConvert('lineId', (v) => v as String),
    moment: $checkedConvert(
      'moment',
      (v) => $enumDecode(_$PhotoMomentEnumMap, v),
    ),
    contentType: $checkedConvert('contentType', (v) => v as String),
    takenAt: $checkedConvert('takenAt', (v) => DateTime.parse(v as String)),
    takenBy: $checkedConvert('takenBy', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$SessionPhotoResponseToJson(
  SessionPhotoResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'clientId': instance.clientId,
  'appointmentId': instance.appointmentId,
  'lineId': instance.lineId,
  'moment': _$PhotoMomentEnumMap[instance.moment]!,
  'contentType': instance.contentType,
  'takenAt': instance.takenAt.toIso8601String(),
  'takenBy': instance.takenBy,
};

const _$PhotoMomentEnumMap = {
  PhotoMoment.BEFORE: 'BEFORE',
  PhotoMoment.AFTER: 'AFTER',
};
