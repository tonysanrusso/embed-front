// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'base_template_version_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BaseTemplateVersionRequest _$BaseTemplateVersionRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('BaseTemplateVersionRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['content']);
  final val = BaseTemplateVersionRequest(
    content: $checkedConvert(
      'content',
      (v) => BaseTemplateContent.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$BaseTemplateVersionRequestToJson(
  BaseTemplateVersionRequest instance,
) => <String, dynamic>{'content': instance.content.toJson()};
