// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_method_fee_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PaymentMethodFeeRequest _$PaymentMethodFeeRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PaymentMethodFeeRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['feePercent']);
  final val = PaymentMethodFeeRequest(
    feePercent: $checkedConvert('feePercent', (v) => v as num),
    feeFixed: $checkedConvert('feeFixed', (v) => v as num?),
  );
  return val;
});

Map<String, dynamic> _$PaymentMethodFeeRequestToJson(
  PaymentMethodFeeRequest instance,
) => <String, dynamic>{
  'feePercent': instance.feePercent,
  'feeFixed': ?instance.feeFixed,
};
