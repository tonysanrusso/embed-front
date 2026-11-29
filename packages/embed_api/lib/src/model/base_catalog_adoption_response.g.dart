// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'base_catalog_adoption_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BaseCatalogAdoptionResponse _$BaseCatalogAdoptionResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('BaseCatalogAdoptionResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['created']);
  final val = BaseCatalogAdoptionResponse(
    created: $checkedConvert('created', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$BaseCatalogAdoptionResponseToJson(
  BaseCatalogAdoptionResponse instance,
) => <String, dynamic>{'created': instance.created};
