// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_photo_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SessionPhotoRequest _$SessionPhotoRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SessionPhotoRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['moment', 'content']);
      final val = SessionPhotoRequest(
        moment: $checkedConvert(
          'moment',
          (v) => $enumDecode(_$PhotoMomentEnumMap, v),
        ),
        content: $checkedConvert('content', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$SessionPhotoRequestToJson(
  SessionPhotoRequest instance,
) => <String, dynamic>{
  'moment': _$PhotoMomentEnumMap[instance.moment]!,
  'content': instance.content,
};

const _$PhotoMomentEnumMap = {
  PhotoMoment.BEFORE: 'BEFORE',
  PhotoMoment.AFTER: 'AFTER',
};
