// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_method_order_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PaymentMethodOrderRequest _$PaymentMethodOrderRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PaymentMethodOrderRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['paymentMethodIds']);
  final val = PaymentMethodOrderRequest(
    paymentMethodIds: $checkedConvert(
      'paymentMethodIds',
      (v) => (v as List<dynamic>).map((e) => e as String).toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$PaymentMethodOrderRequestToJson(
  PaymentMethodOrderRequest instance,
) => <String, dynamic>{'paymentMethodIds': instance.paymentMethodIds};
