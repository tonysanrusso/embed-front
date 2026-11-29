// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'base_catalog_adoption_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BaseCatalogAdoptionRequest _$BaseCatalogAdoptionRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('BaseCatalogAdoptionRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['services']);
  final val = BaseCatalogAdoptionRequest(
    professionalIds: $checkedConvert(
      'professionalIds',
      (v) => (v as List<dynamic>?)?.map((e) => e as String).toSet(),
    ),
    services: $checkedConvert(
      'services',
      (v) => (v as List<dynamic>)
          .map(
            (e) => BaseCatalogAdoptionRequestServicesInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$BaseCatalogAdoptionRequestToJson(
  BaseCatalogAdoptionRequest instance,
) => <String, dynamic>{
  'professionalIds': ?instance.professionalIds?.toList(),
  'services': instance.services.map((e) => e.toJson()).toList(),
};
