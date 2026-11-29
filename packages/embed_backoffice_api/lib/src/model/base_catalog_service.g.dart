// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'base_catalog_service.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BaseCatalogService _$BaseCatalogServiceFromJson(Map<String, dynamic> json) =>
    $checkedCreate('BaseCatalogService', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['categoryName', 'name', 'durationMinutes'],
      );
      final val = BaseCatalogService(
        id: $checkedConvert('id', (v) => v as String?),
        categoryName: $checkedConvert('categoryName', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        durationMinutes: $checkedConvert(
          'durationMinutes',
          (v) => (v as num).toInt(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$BaseCatalogServiceToJson(BaseCatalogService instance) =>
    <String, dynamic>{
      'id': ?instance.id,
      'categoryName': instance.categoryName,
      'name': instance.name,
      'durationMinutes': instance.durationMinutes,
    };
