// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'base_catalog_adoption_request_services_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BaseCatalogAdoptionRequestServicesInner
_$BaseCatalogAdoptionRequestServicesInnerFromJson(Map<String, dynamic> json) =>
    $checkedCreate('BaseCatalogAdoptionRequestServicesInner', json, (
      $checkedConvert,
    ) {
      $checkKeys(json, requiredKeys: const ['baseServiceId', 'price']);
      final val = BaseCatalogAdoptionRequestServicesInner(
        baseServiceId: $checkedConvert('baseServiceId', (v) => v as String),
        price: $checkedConvert('price', (v) => v as num),
      );
      return val;
    });

Map<String, dynamic> _$BaseCatalogAdoptionRequestServicesInnerToJson(
  BaseCatalogAdoptionRequestServicesInner instance,
) => <String, dynamic>{
  'baseServiceId': instance.baseServiceId,
  'price': instance.price,
};
