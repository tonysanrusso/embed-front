// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'availability_line_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AvailabilityLineRequest _$AvailabilityLineRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AvailabilityLineRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['serviceId', 'professionalId']);
  final val = AvailabilityLineRequest(
    serviceId: $checkedConvert('serviceId', (v) => v as String),
    variantId: $checkedConvert('variantId', (v) => v as String?),
    professionalId: $checkedConvert('professionalId', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$AvailabilityLineRequestToJson(
  AvailabilityLineRequest instance,
) => <String, dynamic>{
  'serviceId': instance.serviceId,
  'variantId': ?instance.variantId,
  'professionalId': instance.professionalId,
};
