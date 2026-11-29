// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'base_template_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BaseTemplateResponse _$BaseTemplateResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('BaseTemplateResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'countryCode',
      'type',
      'name',
      'active',
      'versionNumber',
      'content',
      'publishedAt',
    ],
  );
  final val = BaseTemplateResponse(
    id: $checkedConvert('id', (v) => v as String),
    countryCode: $checkedConvert('countryCode', (v) => v as String),
    type: $checkedConvert(
      'type',
      (v) => $enumDecode(_$BaseTemplateTypeEnumMap, v),
    ),
    name: $checkedConvert('name', (v) => v as String),
    active: $checkedConvert('active', (v) => v as bool),
    versionNumber: $checkedConvert('versionNumber', (v) => (v as num).toInt()),
    content: $checkedConvert(
      'content',
      (v) => BaseTemplateContent.fromJson(v as Map<String, dynamic>),
    ),
    publishedAt: $checkedConvert(
      'publishedAt',
      (v) => DateTime.parse(v as String),
    ),
  );
  return val;
});

Map<String, dynamic> _$BaseTemplateResponseToJson(
  BaseTemplateResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'countryCode': instance.countryCode,
  'type': _$BaseTemplateTypeEnumMap[instance.type]!,
  'name': instance.name,
  'active': instance.active,
  'versionNumber': instance.versionNumber,
  'content': instance.content.toJson(),
  'publishedAt': instance.publishedAt.toIso8601String(),
};

const _$BaseTemplateTypeEnumMap = {
  BaseTemplateType.HEALTH_QUESTIONNAIRE: 'HEALTH_QUESTIONNAIRE',
  BaseTemplateType.TREATMENT_QUESTIONS: 'TREATMENT_QUESTIONS',
  BaseTemplateType.CONSENT: 'CONSENT',
  BaseTemplateType.PHOTO_AUTHORIZATION: 'PHOTO_AUTHORIZATION',
  BaseTemplateType.PRIVACY_POLICY: 'PRIVACY_POLICY',
  BaseTemplateType.MARKETING_CONSENT: 'MARKETING_CONSENT',
  BaseTemplateType.PHOTO_PUBLICITY: 'PHOTO_PUBLICITY',
};
