// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'template_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TemplateResponse _$TemplateResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('TemplateResponse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'type',
          'name',
          'origin',
          'active',
          'usable',
          'baseUpdateAvailable',
        ],
      );
      final val = TemplateResponse(
        id: $checkedConvert('id', (v) => v as String),
        type: $checkedConvert(
          'type',
          (v) => $enumDecode(_$TemplateTypeEnumMap, v),
        ),
        name: $checkedConvert('name', (v) => v as String),
        origin: $checkedConvert(
          'origin',
          (v) => $enumDecode(_$TemplateOriginEnumMap, v),
        ),
        active: $checkedConvert('active', (v) => v as bool),
        usable: $checkedConvert('usable', (v) => v as bool),
        baseUpdateAvailable: $checkedConvert(
          'baseUpdateAvailable',
          (v) => v as bool,
        ),
        consentValidityMonths: $checkedConvert(
          'consentValidityMonths',
          (v) => (v as num?)?.toInt(),
        ),
        current: $checkedConvert(
          'current',
          (v) => v == null
              ? null
              : TemplateVersionResponse.fromJson(v as Map<String, dynamic>),
        ),
        draft: $checkedConvert(
          'draft',
          (v) => v == null
              ? null
              : TemplateVersionResponse.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$TemplateResponseToJson(TemplateResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': _$TemplateTypeEnumMap[instance.type]!,
      'name': instance.name,
      'origin': _$TemplateOriginEnumMap[instance.origin]!,
      'active': instance.active,
      'usable': instance.usable,
      'baseUpdateAvailable': instance.baseUpdateAvailable,
      'consentValidityMonths': ?instance.consentValidityMonths,
      'current': ?instance.current?.toJson(),
      'draft': ?instance.draft?.toJson(),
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

const _$TemplateOriginEnumMap = {
  TemplateOrigin.BASE: 'BASE',
  TemplateOrigin.OWN: 'OWN',
};
