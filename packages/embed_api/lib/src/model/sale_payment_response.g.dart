// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sale_payment_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SalePaymentResponse _$SalePaymentResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SalePaymentResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'direction',
      'paymentMethodId',
      'paymentMethodCode',
      'paymentMethodName',
      'amount',
      'paidAt',
      'receivedBy',
    ],
  );
  final val = SalePaymentResponse(
    id: $checkedConvert('id', (v) => v as String),
    direction: $checkedConvert(
      'direction',
      (v) => $enumDecode(_$PaymentDirectionEnumMap, v),
    ),
    paymentMethodId: $checkedConvert('paymentMethodId', (v) => v as String),
    paymentMethodCode: $checkedConvert('paymentMethodCode', (v) => v as String),
    paymentMethodName: $checkedConvert('paymentMethodName', (v) => v as String),
    amount: $checkedConvert('amount', (v) => v as num),
    operationNumber: $checkedConvert('operationNumber', (v) => v as String?),
    cashReceived: $checkedConvert('cashReceived', (v) => v as num?),
    changeGiven: $checkedConvert('changeGiven', (v) => v as num?),
    paidAt: $checkedConvert('paidAt', (v) => DateTime.parse(v as String)),
    receivedBy: $checkedConvert('receivedBy', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$SalePaymentResponseToJson(
  SalePaymentResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'direction': _$PaymentDirectionEnumMap[instance.direction]!,
  'paymentMethodId': instance.paymentMethodId,
  'paymentMethodCode': instance.paymentMethodCode,
  'paymentMethodName': instance.paymentMethodName,
  'amount': instance.amount,
  'operationNumber': ?instance.operationNumber,
  'cashReceived': ?instance.cashReceived,
  'changeGiven': ?instance.changeGiven,
  'paidAt': instance.paidAt.toIso8601String(),
  'receivedBy': instance.receivedBy,
};

const _$PaymentDirectionEnumMap = {
  PaymentDirection.CHARGE: 'CHARGE',
  PaymentDirection.REFUND: 'REFUND',
};
