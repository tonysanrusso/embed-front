// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'template_create_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TemplateCreateRequest _$TemplateCreateRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('TemplateCreateRequest', json, ($checkedConvert) {
  final val = TemplateCreateRequest(
    baseTemplateId: $checkedConvert('baseTemplateId', (v) => v as String?),
    type: $checkedConvert(
      'type',
      (v) => $enumDecodeNullable(_$TemplateTypeEnumMap, v),
    ),
    name: $checkedConvert('name', (v) => v as String?),
    content: $checkedConvert(
      'content',
      (v) => v == null
          ? null
          : TemplateContent.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$TemplateCreateRequestToJson(
  TemplateCreateRequest instance,
) => <String, dynamic>{
  'baseTemplateId': ?instance.baseTemplateId,
  'type': ?_$TemplateTypeEnumMap[instance.type],
  'name': ?instance.name,
  'content': ?instance.content?.toJson(),
};

const _$TemplateTypeEnumMap = {
  TemplateType.HEALTH_QUESTIONNAIRE: 'HEALTH_QUESTIONNAIRE',
  TemplateType.TREATMENT_QUESTIONS: 'TREATMENT_QUESTIONS',
  TemplateType.CONSENT: 'CONSENT',
  TemplateType.PHOTO_AUTHORIZATION: 'PHOTO_AUTHORIZATION',
  TemplateType.PRIVACY_POLICY: 'PRIVACY_POLICY',
  TemplateType.MARKETING_CONSENT: 'MARKETING_CONSENT',
  TemplateType.PHOTO_PUBLICITY: 'PHOTO_PUBLICITY',
};
