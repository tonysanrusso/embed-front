// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sale_payment_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SalePaymentItem _$SalePaymentItemFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SalePaymentItem', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['paymentMethodId', 'amount']);
      final val = SalePaymentItem(
        paymentMethodId: $checkedConvert('paymentMethodId', (v) => v as String),
        amount: $checkedConvert('amount', (v) => v as num),
        cashReceived: $checkedConvert('cashReceived', (v) => v as num?),
      );
      return val;
    });

Map<String, dynamic> _$SalePaymentItemToJson(SalePaymentItem instance) =>
    <String, dynamic>{
      'paymentMethodId': instance.paymentMethodId,
      'amount': instance.amount,
      'cashReceived': ?instance.cashReceived,
    };
