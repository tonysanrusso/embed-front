// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sale_line_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SaleLineResponse _$SaleLineResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SaleLineResponse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'type',
          'description',
          'quantity',
          'unitPrice',
          'lineDiscount',
          'discountAmount',
          'taxRate',
          'taxBase',
          'taxAmount',
          'total',
        ],
      );
      final val = SaleLineResponse(
        id: $checkedConvert('id', (v) => v as String),
        type: $checkedConvert(
          'type',
          (v) => $enumDecode(_$SaleLineTypeEnumMap, v),
        ),
        appointmentLineId: $checkedConvert(
          'appointmentLineId',
          (v) => v as String?,
        ),
        serviceId: $checkedConvert('serviceId', (v) => v as String?),
        variantId: $checkedConvert('variantId', (v) => v as String?),
        productId: $checkedConvert('productId', (v) => v as String?),
        professionalId: $checkedConvert('professionalId', (v) => v as String?),
        description: $checkedConvert('description', (v) => v as String),
        quantity: $checkedConvert('quantity', (v) => v as num),
        unitPrice: $checkedConvert('unitPrice', (v) => v as num),
        lineDiscount: $checkedConvert('lineDiscount', (v) => v as num),
        discountAmount: $checkedConvert('discountAmount', (v) => v as num),
        taxRate: $checkedConvert('taxRate', (v) => v as num),
        taxBase: $checkedConvert('taxBase', (v) => v as num),
        taxAmount: $checkedConvert('taxAmount', (v) => v as num),
        total: $checkedConvert('total', (v) => v as num),
      );
      return val;
    });

Map<String, dynamic> _$SaleLineResponseToJson(SaleLineResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': _$SaleLineTypeEnumMap[instance.type]!,
      'appointmentLineId': ?instance.appointmentLineId,
      'serviceId': ?instance.serviceId,
      'variantId': ?instance.variantId,
      'productId': ?instance.productId,
      'professionalId': ?instance.professionalId,
      'description': instance.description,
      'quantity': instance.quantity,
      'unitPrice': instance.unitPrice,
      'lineDiscount': instance.lineDiscount,
      'discountAmount': instance.discountAmount,
      'taxRate': instance.taxRate,
      'taxBase': instance.taxBase,
      'taxAmount': instance.taxAmount,
      'total': instance.total,
    };

const _$SaleLineTypeEnumMap = {
  SaleLineType.SERVICE: 'SERVICE',
  SaleLineType.PRODUCT: 'PRODUCT',
  SaleLineType.DEPOSIT: 'DEPOSIT',
};
