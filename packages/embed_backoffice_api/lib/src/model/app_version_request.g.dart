// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_version_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppVersionRequest _$AppVersionRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AppVersionRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['minSupportedVersion']);
      final val = AppVersionRequest(
        minSupportedVersion: $checkedConvert(
          'minSupportedVersion',
          (v) => v as String,
        ),
      );
      return val;
    });

Map<String, dynamic> _$AppVersionRequestToJson(AppVersionRequest instance) =>
    <String, dynamic>{'minSupportedVersion': instance.minSupportedVersion};
