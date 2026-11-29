// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'credit_refund_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreditRefundRequest _$CreditRefundRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CreditRefundRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['amount', 'paymentMethodId']);
      final val = CreditRefundRequest(
        amount: $checkedConvert('amount', (v) => v as num),
        paymentMethodId: $checkedConvert('paymentMethodId', (v) => v as String),
        note: $checkedConvert('note', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$CreditRefundRequestToJson(
  CreditRefundRequest instance,
) => <String, dynamic>{
  'amount': instance.amount,
  'paymentMethodId': instance.paymentMethodId,
  'note': ?instance.note,
};
