// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'service_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ServiceRequest _$ServiceRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ServiceRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['categoryId', 'name', 'basePrice']);
  final val = ServiceRequest(
    categoryId: $checkedConvert('categoryId', (v) => v as String),
    name: $checkedConvert('name', (v) => v as String),
    internalDescription: $checkedConvert(
      'internalDescription',
      (v) => v as String?,
    ),
    basePrice: $checkedConvert('basePrice', (v) => v as num),
    taxTypeId: $checkedConvert('taxTypeId', (v) => v as String?),
    durationMinutes: $checkedConvert(
      'durationMinutes',
      (v) => (v as num?)?.toInt(),
    ),
    cleanupMinutes: $checkedConvert(
      'cleanupMinutes',
      (v) => (v as num?)?.toInt() ?? 0,
    ),
    cleanupOccupiesProfessional: $checkedConvert(
      'cleanupOccupiesProfessional',
      (v) => v as bool? ?? false,
    ),
    depositType: $checkedConvert(
      'depositType',
      (v) => $enumDecodeNullable(_$DepositTypeEnumMap, v) ?? DepositType.NONE,
    ),
    depositValue: $checkedConvert('depositValue', (v) => v as num?),
    registrationLevel: $checkedConvert(
      'registrationLevel',
      (v) =>
          $enumDecodeNullable(_$RegistrationLevelEnumMap, v) ??
          RegistrationLevel.WALK_IN,
    ),
    requiresHealthQuestionnaire: $checkedConvert(
      'requiresHealthQuestionnaire',
      (v) => v as bool? ?? false,
    ),
    photosPolicy: $checkedConvert(
      'photosPolicy',
      (v) => $enumDecodeNullable(_$PhotosPolicyEnumMap, v) ?? PhotosPolicy.NONE,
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
    sortOrder: $checkedConvert('sortOrder', (v) => (v as num?)?.toInt() ?? 0),
    active: $checkedConvert('active', (v) => v as bool? ?? true),
    phases: $checkedConvert(
      'phases',
      (v) => (v as List<dynamic>?)
          ?.map((e) => ServicePhase.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    variants: $checkedConvert(
      'variants',
      (v) => (v as List<dynamic>?)
          ?.map((e) => ServiceVariant.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    roomIds: $checkedConvert(
      'roomIds',
      (v) => (v as List<dynamic>?)?.map((e) => e as String).toSet(),
    ),
    equipmentIds: $checkedConvert(
      'equipmentIds',
      (v) => (v as List<dynamic>?)?.map((e) => e as String).toSet(),
    ),
    professionalIds: $checkedConvert(
      'professionalIds',
      (v) => (v as List<dynamic>?)?.map((e) => e as String).toSet(),
    ),
    levelPrices: $checkedConvert(
      'levelPrices',
      (v) => (v as List<dynamic>?)
          ?.map((e) => LevelPrice.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    professionalPrices: $checkedConvert(
      'professionalPrices',
      (v) => (v as List<dynamic>?)
          ?.map((e) => ProfessionalPrice.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$ServiceRequestToJson(
  ServiceRequest instance,
) => <String, dynamic>{
  'categoryId': instance.categoryId,
  'name': instance.name,
  'internalDescription': ?instance.internalDescription,
  'basePrice': instance.basePrice,
  'taxTypeId': ?instance.taxTypeId,
  'durationMinutes': ?instance.durationMinutes,
  'cleanupMinutes': ?instance.cleanupMinutes,
  'cleanupOccupiesProfessional': ?instance.cleanupOccupiesProfessional,
  'depositType': ?_$DepositTypeEnumMap[instance.depositType],
  'depositValue': ?instance.depositValue,
  'registrationLevel': ?_$RegistrationLevelEnumMap[instance.registrationLevel],
  'requiresHealthQuestionnaire': ?instance.requiresHealthQuestionnaire,
  'photosPolicy': ?_$PhotosPolicyEnumMap[instance.photosPolicy],
  'minDaysBetweenSessions': ?instance.minDaysBetweenSessions,
  'consentTemplateId': ?instance.consentTemplateId,
  'treatmentQuestionsTemplateId': ?instance.treatmentQuestionsTemplateId,
  'sessionNoteTemplateId': ?instance.sessionNoteTemplateId,
  'sortOrder': ?instance.sortOrder,
  'active': ?instance.active,
  'phases': ?instance.phases?.map((e) => e.toJson()).toList(),
  'variants': ?instance.variants?.map((e) => e.toJson()).toList(),
  'roomIds': ?instance.roomIds?.toList(),
  'equipmentIds': ?instance.equipmentIds?.toList(),
  'professionalIds': ?instance.professionalIds?.toList(),
  'levelPrices': ?instance.levelPrices?.map((e) => e.toJson()).toList(),
  'professionalPrices': ?instance.professionalPrices
      ?.map((e) => e.toJson())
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
