// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'refund_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RefundRequest _$RefundRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('RefundRequest', json, ($checkedConvert) {
  final val = RefundRequest(
    toCredit: $checkedConvert('toCredit', (v) => v as bool? ?? false),
    paymentMethodId: $checkedConvert('paymentMethodId', (v) => v as String?),
    operationNumber: $checkedConvert('operationNumber', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$RefundRequestToJson(RefundRequest instance) =>
    <String, dynamic>{
      'toCredit': ?instance.toCredit,
      'paymentMethodId': ?instance.paymentMethodId,
      'operationNumber': ?instance.operationNumber,
    };
