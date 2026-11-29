// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'base_template_create_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BaseTemplateCreateRequest _$BaseTemplateCreateRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('BaseTemplateCreateRequest', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['countryCode', 'type', 'name', 'content'],
  );
  final val = BaseTemplateCreateRequest(
    countryCode: $checkedConvert('countryCode', (v) => v as String),
    type: $checkedConvert(
      'type',
      (v) => $enumDecode(_$BaseTemplateTypeEnumMap, v),
    ),
    name: $checkedConvert('name', (v) => v as String),
    content: $checkedConvert(
      'content',
      (v) => BaseTemplateContent.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$BaseTemplateCreateRequestToJson(
  BaseTemplateCreateRequest instance,
) => <String, dynamic>{
  'countryCode': instance.countryCode,
  'type': _$BaseTemplateTypeEnumMap[instance.type]!,
  'name': instance.name,
  'content': instance.content.toJson(),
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
