// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'base_catalog_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BaseCatalogResponse _$BaseCatalogResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('BaseCatalogResponse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'countryCode',
          'centerType',
          'name',
          'active',
          'services',
        ],
      );
      final val = BaseCatalogResponse(
        id: $checkedConvert('id', (v) => v as String),
        countryCode: $checkedConvert('countryCode', (v) => v as String),
        centerType: $checkedConvert('centerType', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        active: $checkedConvert('active', (v) => v as bool),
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

Map<String, dynamic> _$BaseCatalogResponseToJson(
  BaseCatalogResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'countryCode': instance.countryCode,
  'centerType': instance.centerType,
  'name': instance.name,
  'active': instance.active,
  'services': instance.services.map((e) => e.toJson()).toList(),
};
