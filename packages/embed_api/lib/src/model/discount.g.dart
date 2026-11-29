// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'discount.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Discount _$DiscountFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Discount', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['type', 'value']);
      final val = Discount(
        type: $checkedConvert(
          'type',
          (v) => $enumDecode(_$DiscountTypeEnumMap, v),
        ),
        value: $checkedConvert('value', (v) => v as num),
      );
      return val;
    });

Map<String, dynamic> _$DiscountToJson(Discount instance) => <String, dynamic>{
  'type': _$DiscountTypeEnumMap[instance.type]!,
  'value': instance.value,
};

const _$DiscountTypeEnumMap = {
  DiscountType.PERCENT: 'PERCENT',
  DiscountType.AMOUNT: 'AMOUNT',
};
