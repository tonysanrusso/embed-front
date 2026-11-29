// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_version_policy_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppVersionPolicyResponse _$AppVersionPolicyResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AppVersionPolicyResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['minSupportedVersion']);
  final val = AppVersionPolicyResponse(
    minSupportedVersion: $checkedConvert(
      'minSupportedVersion',
      (v) => v as String,
    ),
  );
  return val;
});

Map<String, dynamic> _$AppVersionPolicyResponseToJson(
  AppVersionPolicyResponse instance,
) => <String, dynamic>{'minSupportedVersion': instance.minSupportedVersion};
