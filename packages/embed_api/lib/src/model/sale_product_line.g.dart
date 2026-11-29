// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sale_product_line.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SaleProductLine _$SaleProductLineFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SaleProductLine', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['productId']);
      final val = SaleProductLine(
        productId: $checkedConvert('productId', (v) => v as String),
        quantity: $checkedConvert('quantity', (v) => v as num? ?? 1),
        professionalId: $checkedConvert('professionalId', (v) => v as String?),
        discount: $checkedConvert(
          'discount',
          (v) =>
              v == null ? null : Discount.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$SaleProductLineToJson(SaleProductLine instance) =>
    <String, dynamic>{
      'productId': instance.productId,
      'quantity': ?instance.quantity,
      'professionalId': ?instance.professionalId,
      'discount': ?instance.discount?.toJson(),
    };
