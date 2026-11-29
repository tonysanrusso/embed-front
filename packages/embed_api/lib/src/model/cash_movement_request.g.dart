// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_movement_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CashMovementRequest _$CashMovementRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CashMovementRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['type', 'amount', 'reason']);
      final val = CashMovementRequest(
        type: $checkedConvert(
          'type',
          (v) => $enumDecode(_$CashMovementTypeEnumMap, v),
        ),
        amount: $checkedConvert('amount', (v) => v as num),
        reason: $checkedConvert('reason', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$CashMovementRequestToJson(
  CashMovementRequest instance,
) => <String, dynamic>{
  'type': _$CashMovementTypeEnumMap[instance.type]!,
  'amount': instance.amount,
  'reason': instance.reason,
};

const _$CashMovementTypeEnumMap = {
  CashMovementType.IN: 'IN',
  CashMovementType.OUT: 'OUT',
};
