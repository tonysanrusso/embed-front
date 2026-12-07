// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_method_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PaymentMethodResponse _$PaymentMethodResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PaymentMethodResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'code',
      'name',
      'kind',
      'allowsOperationNumber',
      'enabled',
      'sortOrder',
      'feePercent',
      'feeFixed',
    ],
  );
  final val = PaymentMethodResponse(
    id: $checkedConvert('id', (v) => v as String),
    code: $checkedConvert('code', (v) => v as String),
    name: $checkedConvert('name', (v) => v as String),
    kind: $checkedConvert(
      'kind',
      (v) => $enumDecode(_$PaymentMethodKindEnumMap, v),
    ),
    allowsOperationNumber: $checkedConvert(
      'allowsOperationNumber',
      (v) => v as bool,
    ),
    enabled: $checkedConvert('enabled', (v) => v as bool),
    sortOrder: $checkedConvert('sortOrder', (v) => (v as num).toInt()),
    feePercent: $checkedConvert('feePercent', (v) => v as num),
    feeFixed: $checkedConvert('feeFixed', (v) => v as num),
  );
  return val;
});

Map<String, dynamic> _$PaymentMethodResponseToJson(
  PaymentMethodResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'code': instance.code,
  'name': instance.name,
  'kind': _$PaymentMethodKindEnumMap[instance.kind]!,
  'allowsOperationNumber': instance.allowsOperationNumber,
  'enabled': instance.enabled,
  'sortOrder': instance.sortOrder,
  'feePercent': instance.feePercent,
  'feeFixed': instance.feeFixed,
};

const _$PaymentMethodKindEnumMap = {
  PaymentMethodKind.CASH: 'CASH',
  PaymentMethodKind.CARD: 'CARD',
  PaymentMethodKind.WALLET: 'WALLET',
  PaymentMethodKind.TRANSFER: 'TRANSFER',
};
