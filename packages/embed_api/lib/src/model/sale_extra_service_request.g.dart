// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sale_extra_service_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SaleExtraServiceRequest _$SaleExtraServiceRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SaleExtraServiceRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['serviceId', 'professionalId']);
  final val = SaleExtraServiceRequest(
    serviceId: $checkedConvert('serviceId', (v) => v as String),
    variantId: $checkedConvert('variantId', (v) => v as String?),
    professionalId: $checkedConvert('professionalId', (v) => v as String),
    roomId: $checkedConvert('roomId', (v) => v as String?),
    startedAt: $checkedConvert(
      'startedAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    finishedAt: $checkedConvert(
      'finishedAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
  );
  return val;
});

Map<String, dynamic> _$SaleExtraServiceRequestToJson(
  SaleExtraServiceRequest instance,
) => <String, dynamic>{
  'serviceId': instance.serviceId,
  'variantId': ?instance.variantId,
  'professionalId': instance.professionalId,
  'roomId': ?instance.roomId,
  'startedAt': ?instance.startedAt?.toIso8601String(),
  'finishedAt': ?instance.finishedAt?.toIso8601String(),
};
