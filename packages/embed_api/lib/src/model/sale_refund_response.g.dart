// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sale_refund_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SaleRefundResponse _$SaleRefundResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SaleRefundResponse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'saleId',
          'amount',
          'currency',
          'moneyRefunded',
          'creditAdded',
          'reason',
          'refundedBy',
          'refundedAt',
          'lines',
        ],
      );
      final val = SaleRefundResponse(
        id: $checkedConvert('id', (v) => v as String),
        saleId: $checkedConvert('saleId', (v) => v as String),
        amount: $checkedConvert('amount', (v) => v as num),
        currency: $checkedConvert('currency', (v) => v as String),
        moneyRefunded: $checkedConvert('moneyRefunded', (v) => v as num),
        creditAdded: $checkedConvert('creditAdded', (v) => v as num),
        reason: $checkedConvert('reason', (v) => v as String),
        refundedBy: $checkedConvert('refundedBy', (v) => v as String),
        refundedAt: $checkedConvert(
          'refundedAt',
          (v) => DateTime.parse(v as String),
        ),
        lines: $checkedConvert(
          'lines',
          (v) => (v as List<dynamic>)
              .map(
                (e) =>
                    SaleRefundLineResponse.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$SaleRefundResponseToJson(SaleRefundResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'saleId': instance.saleId,
      'amount': instance.amount,
      'currency': instance.currency,
      'moneyRefunded': instance.moneyRefunded,
      'creditAdded': instance.creditAdded,
      'reason': instance.reason,
      'refundedBy': instance.refundedBy,
      'refundedAt': instance.refundedAt.toIso8601String(),
      'lines': instance.lines.map((e) => e.toJson()).toList(),
    };
