// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_movement_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CashMovementResponse _$CashMovementResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CashMovementResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'type',
      'amount',
      'reason',
      'recordedBy',
      'occurredAt',
    ],
  );
  final val = CashMovementResponse(
    id: $checkedConvert('id', (v) => v as String),
    type: $checkedConvert(
      'type',
      (v) => $enumDecode(_$CashMovementTypeEnumMap, v),
    ),
    amount: $checkedConvert('amount', (v) => v as num),
    reason: $checkedConvert('reason', (v) => v as String),
    recordedBy: $checkedConvert('recordedBy', (v) => v as String),
    recordedByName: $checkedConvert('recordedByName', (v) => v as String?),
    occurredAt: $checkedConvert(
      'occurredAt',
      (v) => DateTime.parse(v as String),
    ),
  );
  return val;
});

Map<String, dynamic> _$CashMovementResponseToJson(
  CashMovementResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'type': _$CashMovementTypeEnumMap[instance.type]!,
  'amount': instance.amount,
  'reason': instance.reason,
  'recordedBy': instance.recordedBy,
  'recordedByName': ?instance.recordedByName,
  'occurredAt': instance.occurredAt.toIso8601String(),
};

const _$CashMovementTypeEnumMap = {
  CashMovementType.IN: 'IN',
  CashMovementType.OUT: 'OUT',
};
