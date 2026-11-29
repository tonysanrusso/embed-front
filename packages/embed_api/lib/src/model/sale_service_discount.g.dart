// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sale_service_discount.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SaleServiceDiscount _$SaleServiceDiscountFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SaleServiceDiscount', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['appointmentLineId', 'discount']);
      final val = SaleServiceDiscount(
        appointmentLineId: $checkedConvert(
          'appointmentLineId',
          (v) => v as String,
        ),
        discount: $checkedConvert(
          'discount',
          (v) => Discount.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$SaleServiceDiscountToJson(
  SaleServiceDiscount instance,
) => <String, dynamic>{
  'appointmentLineId': instance.appointmentLineId,
  'discount': instance.discount.toJson(),
};
