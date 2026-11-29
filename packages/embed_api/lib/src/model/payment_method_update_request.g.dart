// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_method_update_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PaymentMethodUpdateRequest _$PaymentMethodUpdateRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PaymentMethodUpdateRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['enabled']);
  final val = PaymentMethodUpdateRequest(
    enabled: $checkedConvert('enabled', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$PaymentMethodUpdateRequestToJson(
  PaymentMethodUpdateRequest instance,
) => <String, dynamic>{'enabled': instance.enabled};
