// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'credit_movement_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreditMovementResponse _$CreditMovementResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CreditMovementResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'origin', 'amount', 'occurredAt'],
  );
  final val = CreditMovementResponse(
    id: $checkedConvert('id', (v) => v as String),
    origin: $checkedConvert(
      'origin',
      (v) => $enumDecode(_$CreditOriginEnumMap, v),
    ),
    amount: $checkedConvert('amount', (v) => v as num),
    depositId: $checkedConvert('depositId', (v) => v as String?),
    saleId: $checkedConvert('saleId', (v) => v as String?),
    expiresOn: $checkedConvert('expiresOn', (v) => v as String?),
    note: $checkedConvert('note', (v) => v as String?),
    recordedBy: $checkedConvert('recordedBy', (v) => v as String?),
    occurredAt: $checkedConvert(
      'occurredAt',
      (v) => DateTime.parse(v as String),
    ),
  );
  return val;
});

Map<String, dynamic> _$CreditMovementResponseToJson(
  CreditMovementResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'origin': _$CreditOriginEnumMap[instance.origin]!,
  'amount': instance.amount,
  'depositId': ?instance.depositId,
  'saleId': ?instance.saleId,
  'expiresOn': ?instance.expiresOn,
  'note': ?instance.note,
  'recordedBy': ?instance.recordedBy,
  'occurredAt': instance.occurredAt.toIso8601String(),
};

const _$CreditOriginEnumMap = {
  CreditOrigin.DEPOSIT: 'DEPOSIT',
  CreditOrigin.UNPERFORMED_SERVICE: 'UNPERFORMED_SERVICE',
  CreditOrigin.SALE_VOID: 'SALE_VOID',
  CreditOrigin.SALE_USE: 'SALE_USE',
  CreditOrigin.CASH_REFUND: 'CASH_REFUND',
  CreditOrigin.EXPIRY: 'EXPIRY',
};
