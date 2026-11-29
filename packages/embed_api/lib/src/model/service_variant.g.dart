// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'service_variant.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ServiceVariant _$ServiceVariantFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ServiceVariant', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['name']);
      final val = ServiceVariant(
        id: $checkedConvert('id', (v) => v as String?),
        name: $checkedConvert('name', (v) => v as String),
        durationMinutes: $checkedConvert(
          'durationMinutes',
          (v) => (v as num?)?.toInt(),
        ),
        basePrice: $checkedConvert('basePrice', (v) => v as num?),
        active: $checkedConvert('active', (v) => v as bool? ?? true),
        phases: $checkedConvert(
          'phases',
          (v) => (v as List<dynamic>?)
              ?.map((e) => ServicePhase.fromJson(e as Map<String, dynamic>))
              .toList(),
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
              ?.map(
                (e) => ProfessionalPrice.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ServiceVariantToJson(ServiceVariant instance) =>
    <String, dynamic>{
      'id': ?instance.id,
      'name': instance.name,
      'durationMinutes': ?instance.durationMinutes,
      'basePrice': ?instance.basePrice,
      'active': ?instance.active,
      'phases': ?instance.phases?.map((e) => e.toJson()).toList(),
      'levelPrices': ?instance.levelPrices?.map((e) => e.toJson()).toList(),
      'professionalPrices': ?instance.professionalPrices
          ?.map((e) => e.toJson())
          .toList(),
    };
