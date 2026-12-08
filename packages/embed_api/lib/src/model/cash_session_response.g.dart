// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_session_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CashSessionResponse _$CashSessionResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CashSessionResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'open',
      'currency',
      'openedBy',
      'openedAt',
      'openingFloat',
      'expectedCash',
      'cashBreakdown',
      'byMethod',
      'movements',
      'sales',
    ],
  );
  final val = CashSessionResponse(
    id: $checkedConvert('id', (v) => v as String),
    open: $checkedConvert('open', (v) => v as bool),
    currency: $checkedConvert('currency', (v) => v as String),
    openedBy: $checkedConvert('openedBy', (v) => v as String),
    openedAt: $checkedConvert('openedAt', (v) => DateTime.parse(v as String)),
    openingFloat: $checkedConvert('openingFloat', (v) => v as num),
    closedBy: $checkedConvert('closedBy', (v) => v as String?),
    closedAt: $checkedConvert(
      'closedAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    expectedCash: $checkedConvert('expectedCash', (v) => v as num),
    cashBreakdown: $checkedConvert(
      'cashBreakdown',
      (v) => CashBreakdown.fromJson(v as Map<String, dynamic>),
    ),
    countedCash: $checkedConvert('countedCash', (v) => v as num?),
    difference: $checkedConvert('difference', (v) => v as num?),
    closingNotes: $checkedConvert('closingNotes', (v) => v as String?),
    byMethod: $checkedConvert(
      'byMethod',
      (v) => (v as List<dynamic>)
          .map((e) => CashMethodTotal.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    movements: $checkedConvert(
      'movements',
      (v) => (v as List<dynamic>)
          .map((e) => CashMovementResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    sales: $checkedConvert('sales', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$CashSessionResponseToJson(
  CashSessionResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'open': instance.open,
  'currency': instance.currency,
  'openedBy': instance.openedBy,
  'openedAt': instance.openedAt.toIso8601String(),
  'openingFloat': instance.openingFloat,
  'closedBy': ?instance.closedBy,
  'closedAt': ?instance.closedAt?.toIso8601String(),
  'expectedCash': instance.expectedCash,
  'cashBreakdown': instance.cashBreakdown.toJson(),
  'countedCash': ?instance.countedCash,
  'difference': ?instance.difference,
  'closingNotes': ?instance.closingNotes,
  'byMethod': instance.byMethod.map((e) => e.toJson()).toList(),
  'movements': instance.movements.map((e) => e.toJson()).toList(),
  'sales': instance.sales,
};
