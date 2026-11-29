// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_version_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppVersionResponse _$AppVersionResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AppVersionResponse', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['platform', 'minSupportedVersion']);
      final val = AppVersionResponse(
        platform: $checkedConvert(
          'platform',
          (v) => $enumDecode(_$AppVersionPlatformEnumMap, v),
        ),
        minSupportedVersion: $checkedConvert(
          'minSupportedVersion',
          (v) => v as String,
        ),
      );
      return val;
    });

Map<String, dynamic> _$AppVersionResponseToJson(AppVersionResponse instance) =>
    <String, dynamic>{
      'platform': _$AppVersionPlatformEnumMap[instance.platform]!,
      'minSupportedVersion': instance.minSupportedVersion,
    };

const _$AppVersionPlatformEnumMap = {
  AppVersionPlatform.ANDROID: 'ANDROID',
  AppVersionPlatform.WEB: 'WEB',
};
