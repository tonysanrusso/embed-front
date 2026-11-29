// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'base_catalog_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BaseCatalogRequest _$BaseCatalogRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('BaseCatalogRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['name', 'services']);
      final val = BaseCatalogRequest(
        name: $checkedConvert('name', (v) => v as String),
        active: $checkedConvert('active', (v) => v as bool? ?? true),
        services: $checkedConvert(
          'services',
          (v) => (v as List<dynamic>)
              .map(
                (e) => BaseCatalogService.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$BaseCatalogRequestToJson(BaseCatalogRequest instance) =>
    <String, dynamic>{
      'name': instance.name,
      'active': ?instance.active,
      'services': instance.services.map((e) => e.toJson()).toList(),
    };
