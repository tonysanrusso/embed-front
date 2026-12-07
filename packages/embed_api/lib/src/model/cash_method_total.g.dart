// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_method_total.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CashMethodTotal _$CashMethodTotalFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CashMethodTotal', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'paymentMethodId',
          'code',
          'name',
          'kind',
          'charged',
          'refunded',
          'net',
          'fee',
        ],
      );
      final val = CashMethodTotal(
        paymentMethodId: $checkedConvert('paymentMethodId', (v) => v as String),
        code: $checkedConvert('code', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        kind: $checkedConvert(
          'kind',
          (v) => $enumDecode(_$PaymentMethodKindEnumMap, v),
        ),
        charged: $checkedConvert('charged', (v) => v as num),
        refunded: $checkedConvert('refunded', (v) => v as num),
        net: $checkedConvert('net', (v) => v as num),
        fee: $checkedConvert('fee', (v) => v as num),
      );
      return val;
    });

Map<String, dynamic> _$CashMethodTotalToJson(CashMethodTotal instance) =>
    <String, dynamic>{
      'paymentMethodId': instance.paymentMethodId,
      'code': instance.code,
      'name': instance.name,
      'kind': _$PaymentMethodKindEnumMap[instance.kind]!,
      'charged': instance.charged,
      'refunded': instance.refunded,
      'net': instance.net,
      'fee': instance.fee,
    };

const _$PaymentMethodKindEnumMap = {
  PaymentMethodKind.CASH: 'CASH',
  PaymentMethodKind.CARD: 'CARD',
  PaymentMethodKind.WALLET: 'WALLET',
  PaymentMethodKind.TRANSFER: 'TRANSFER',
};
