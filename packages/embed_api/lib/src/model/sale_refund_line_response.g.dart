// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sale_refund_line_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SaleRefundLineResponse _$SaleRefundLineResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SaleRefundLineResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['saleLineId', 'amount']);
  final val = SaleRefundLineResponse(
    saleLineId: $checkedConvert('saleLineId', (v) => v as String),
    amount: $checkedConvert('amount', (v) => v as num),
  );
  return val;
});

Map<String, dynamic> _$SaleRefundLineResponseToJson(
  SaleRefundLineResponse instance,
) => <String, dynamic>{
  'saleLineId': instance.saleLineId,
  'amount': instance.amount,
};
