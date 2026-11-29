// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'service_summary_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ServiceSummaryResponse _$ServiceSummaryResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ServiceSummaryResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'categoryId',
      'name',
      'basePrice',
      'currency',
      'hasVariants',
      'phased',
      'walkInAllowed',
      'active',
    ],
  );
  final val = ServiceSummaryResponse(
    id: $checkedConvert('id', (v) => v as String),
    categoryId: $checkedConvert('categoryId', (v) => v as String),
    name: $checkedConvert('name', (v) => v as String),
    basePrice: $checkedConvert('basePrice', (v) => v as num),
    currency: $checkedConvert('currency', (v) => v as String),
    durationMinutes: $checkedConvert(
      'durationMinutes',
      (v) => (v as num?)?.toInt(),
    ),
    hasVariants: $checkedConvert('hasVariants', (v) => v as bool),
    phased: $checkedConvert('phased', (v) => v as bool),
    walkInAllowed: $checkedConvert('walkInAllowed', (v) => v as bool),
    active: $checkedConvert('active', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$ServiceSummaryResponseToJson(
  ServiceSummaryResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'categoryId': instance.categoryId,
  'name': instance.name,
  'basePrice': instance.basePrice,
  'currency': instance.currency,
  'durationMinutes': ?instance.durationMinutes,
  'hasVariants': instance.hasVariants,
  'phased': instance.phased,
  'walkInAllowed': instance.walkInAllowed,
  'active': instance.active,
};
