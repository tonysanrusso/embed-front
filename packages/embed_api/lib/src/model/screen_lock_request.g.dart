// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'screen_lock_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ScreenLockRequest _$ScreenLockRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ScreenLockRequest', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['sessionLockMinutes', 'lockOnScreenOff'],
      );
      final val = ScreenLockRequest(
        sessionLockMinutes: $checkedConvert(
          'sessionLockMinutes',
          (v) => (v as num).toInt(),
        ),
        lockOnScreenOff: $checkedConvert('lockOnScreenOff', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$ScreenLockRequestToJson(ScreenLockRequest instance) =>
    <String, dynamic>{
      'sessionLockMinutes': instance.sessionLockMinutes,
      'lockOnScreenOff': instance.lockOnScreenOff,
    };
