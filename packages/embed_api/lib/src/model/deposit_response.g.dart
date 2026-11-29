// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'deposit_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DepositResponse _$DepositResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('DepositResponse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'appointmentId',
          'clientId',
          'amount',
          'currency',
          'status',
          'collectedSaleId',
        ],
      );
      final val = DepositResponse(
        id: $checkedConvert('id', (v) => v as String),
        appointmentId: $checkedConvert('appointmentId', (v) => v as String),
        clientId: $checkedConvert('clientId', (v) => v as String),
        amount: $checkedConvert('amount', (v) => v as num),
        currency: $checkedConvert('currency', (v) => v as String),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(_$DepositStatusEnumMap, v),
        ),
        collectedSaleId: $checkedConvert('collectedSaleId', (v) => v as String),
        appliedSaleId: $checkedConvert('appliedSaleId', (v) => v as String?),
        resolvedAt: $checkedConvert(
          'resolvedAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        resolvedBy: $checkedConvert('resolvedBy', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$DepositResponseToJson(DepositResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'appointmentId': instance.appointmentId,
      'clientId': instance.clientId,
      'amount': instance.amount,
      'currency': instance.currency,
      'status': _$DepositStatusEnumMap[instance.status]!,
      'collectedSaleId': instance.collectedSaleId,
      'appliedSaleId': ?instance.appliedSaleId,
      'resolvedAt': ?instance.resolvedAt?.toIso8601String(),
      'resolvedBy': ?instance.resolvedBy,
    };

const _$DepositStatusEnumMap = {
  DepositStatus.COLLECTED: 'COLLECTED',
  DepositStatus.APPLIED: 'APPLIED',
  DepositStatus.REFUNDED: 'REFUNDED',
  DepositStatus.RETAINED: 'RETAINED',
  DepositStatus.CREDITED: 'CREDITED',
};
