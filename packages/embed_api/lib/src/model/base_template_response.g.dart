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
    requiredKeys: const ['id', 'type', 'name', 'versionNumber', 'content'],
  );
  final val = BaseTemplateResponse(
    id: $checkedConvert('id', (v) => v as String),
    type: $checkedConvert('type', (v) => $enumDecode(_$TemplateTypeEnumMap, v)),
    name: $checkedConvert('name', (v) => v as String),
    versionNumber: $checkedConvert('versionNumber', (v) => (v as num).toInt()),
    content: $checkedConvert(
      'content',
      (v) => TemplateContent.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$BaseTemplateResponseToJson(
  BaseTemplateResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'type': _$TemplateTypeEnumMap[instance.type]!,
  'name': instance.name,
  'versionNumber': instance.versionNumber,
  'content': instance.content.toJson(),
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
