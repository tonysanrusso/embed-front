// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'template_version_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TemplateVersionResponse _$TemplateVersionResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('TemplateVersionResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'versionNumber', 'published', 'content'],
  );
  final val = TemplateVersionResponse(
    id: $checkedConvert('id', (v) => v as String),
    versionNumber: $checkedConvert('versionNumber', (v) => (v as num).toInt()),
    published: $checkedConvert('published', (v) => v as bool),
    content: $checkedConvert(
      'content',
      (v) => TemplateContent.fromJson(v as Map<String, dynamic>),
    ),
    publishedAt: $checkedConvert(
      'publishedAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    validatedBy: $checkedConvert('validatedBy', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$TemplateVersionResponseToJson(
  TemplateVersionResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'versionNumber': instance.versionNumber,
  'published': instance.published,
  'content': instance.content.toJson(),
  'publishedAt': ?instance.publishedAt?.toIso8601String(),
  'validatedBy': ?instance.validatedBy,
};
