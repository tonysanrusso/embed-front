// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sale_update_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SaleUpdateRequest _$SaleUpdateRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SaleUpdateRequest', json, ($checkedConvert) {
      final val = SaleUpdateRequest(
        products: $checkedConvert(
          'products',
          (v) => (v as List<dynamic>?)
              ?.map((e) => SaleProductLine.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        serviceDiscounts: $checkedConvert(
          'serviceDiscounts',
          (v) => (v as List<dynamic>?)
              ?.map(
                (e) => SaleServiceDiscount.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
        discount: $checkedConvert(
          'discount',
          (v) =>
              v == null ? null : Discount.fromJson(v as Map<String, dynamic>),
        ),
        creditToApply: $checkedConvert('creditToApply', (v) => v as num?),
        notes: $checkedConvert('notes', (v) => v as String?),
        approvalPin: $checkedConvert('approvalPin', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$SaleUpdateRequestToJson(SaleUpdateRequest instance) =>
    <String, dynamic>{
      'products': ?instance.products?.map((e) => e.toJson()).toList(),
      'serviceDiscounts': ?instance.serviceDiscounts
          ?.map((e) => e.toJson())
          .toList(),
      'discount': ?instance.discount?.toJson(),
      'creditToApply': ?instance.creditToApply,
      'notes': ?instance.notes,
      'approvalPin': ?instance.approvalPin,
    };
