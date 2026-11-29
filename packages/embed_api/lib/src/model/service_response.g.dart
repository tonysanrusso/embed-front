// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'service_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ServiceResponse _$ServiceResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ServiceResponse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'categoryId',
          'name',
          'basePrice',
          'currency',
          'taxTypeId',
          'cleanupMinutes',
          'cleanupOccupiesProfessional',
          'depositType',
          'registrationLevel',
          'requiresHealthQuestionnaire',
          'photosPolicy',
          'sortOrder',
          'active',
          'phases',
          'variants',
          'roomIds',
          'equipmentIds',
          'professionalIds',
          'levelPrices',
          'professionalPrices',
        ],
      );
      final val = ServiceResponse(
        id: $checkedConvert('id', (v) => v as String),
        categoryId: $checkedConvert('categoryId', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        internalDescription: $checkedConvert(
          'internalDescription',
          (v) => v as String?,
        ),
        basePrice: $checkedConvert('basePrice', (v) => v as num),
        currency: $checkedConvert('currency', (v) => v as String),
        taxTypeId: $checkedConvert('taxTypeId', (v) => v as String),
        durationMinutes: $checkedConvert(
          'durationMinutes',
          (v) => (v as num?)?.toInt(),
        ),
        cleanupMinutes: $checkedConvert(
          'cleanupMinutes',
          (v) => (v as num).toInt(),
        ),
        cleanupOccupiesProfessional: $checkedConvert(
          'cleanupOccupiesProfessional',
          (v) => v as bool,
        ),
        depositType: $checkedConvert(
          'depositType',
          (v) => $enumDecode(_$DepositTypeEnumMap, v),
        ),
        depositValue: $checkedConvert('depositValue', (v) => v as num?),
        registrationLevel: $checkedConvert(
          'registrationLevel',
          (v) => $enumDecode(_$RegistrationLevelEnumMap, v),
        ),
        requiresHealthQuestionnaire: $checkedConvert(
          'requiresHealthQuestionnaire',
          (v) => v as bool,
        ),
        photosPolicy: $checkedConvert(
          'photosPolicy',
          (v) => $enumDecode(_$PhotosPolicyEnumMap, v),
        ),
        minDaysBetweenSessions: $checkedConvert(
          'minDaysBetweenSessions',
          (v) => (v as num?)?.toInt(),
        ),
        consentTemplateId: $checkedConvert(
          'consentTemplateId',
          (v) => v as String?,
        ),
        treatmentQuestionsTemplateId: $checkedConvert(
          'treatmentQuestionsTemplateId',
          (v) => v as String?,
        ),
        sessionNoteTemplateId: $checkedConvert(
          'sessionNoteTemplateId',
          (v) => v as String?,
        ),
        sortOrder: $checkedConvert('sortOrder', (v) => (v as num).toInt()),
        active: $checkedConvert('active', (v) => v as bool),
        phases: $checkedConvert(
          'phases',
          (v) => (v as List<dynamic>)
              .map((e) => ServicePhase.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        variants: $checkedConvert(
          'variants',
          (v) => (v as List<dynamic>)
              .map((e) => ServiceVariant.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        roomIds: $checkedConvert(
          'roomIds',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
        equipmentIds: $checkedConvert(
          'equipmentIds',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
        professionalIds: $checkedConvert(
          'professionalIds',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
        levelPrices: $checkedConvert(
          'levelPrices',
          (v) => (v as List<dynamic>)
              .map((e) => LevelPrice.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        professionalPrices: $checkedConvert(
          'professionalPrices',
          (v) => (v as List<dynamic>)
              .map((e) => ProfessionalPrice.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ServiceResponseToJson(
  ServiceResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'categoryId': instance.categoryId,
  'name': instance.name,
  'internalDescription': ?instance.internalDescription,
  'basePrice': instance.basePrice,
  'currency': instance.currency,
  'taxTypeId': instance.taxTypeId,
  'durationMinutes': ?instance.durationMinutes,
  'cleanupMinutes': instance.cleanupMinutes,
  'cleanupOccupiesProfessional': instance.cleanupOccupiesProfessional,
  'depositType': _$DepositTypeEnumMap[instance.depositType]!,
  'depositValue': ?instance.depositValue,
  'registrationLevel': _$RegistrationLevelEnumMap[instance.registrationLevel]!,
  'requiresHealthQuestionnaire': instance.requiresHealthQuestionnaire,
  'photosPolicy': _$PhotosPolicyEnumMap[instance.photosPolicy]!,
  'minDaysBetweenSessions': ?instance.minDaysBetweenSessions,
  'consentTemplateId': ?instance.consentTemplateId,
  'treatmentQuestionsTemplateId': ?instance.treatmentQuestionsTemplateId,
  'sessionNoteTemplateId': ?instance.sessionNoteTemplateId,
  'sortOrder': instance.sortOrder,
  'active': instance.active,
  'phases': instance.phases.map((e) => e.toJson()).toList(),
  'variants': instance.variants.map((e) => e.toJson()).toList(),
  'roomIds': instance.roomIds,
  'equipmentIds': instance.equipmentIds,
  'professionalIds': instance.professionalIds,
  'levelPrices': instance.levelPrices.map((e) => e.toJson()).toList(),
  'professionalPrices': instance.professionalPrices
      .map((e) => e.toJson())
      .toList(),
};

const _$DepositTypeEnumMap = {
  DepositType.NONE: 'NONE',
  DepositType.FIXED: 'FIXED',
  DepositType.PERCENT: 'PERCENT',
};

const _$RegistrationLevelEnumMap = {
  RegistrationLevel.WALK_IN: 'WALK_IN',
  RegistrationLevel.BASIC: 'BASIC',
  RegistrationLevel.FULL: 'FULL',
};

const _$PhotosPolicyEnumMap = {
  PhotosPolicy.NONE: 'NONE',
  PhotosPolicy.RECOMMENDED: 'RECOMMENDED',
  PhotosPolicy.REQUIRED: 'REQUIRED',
};
