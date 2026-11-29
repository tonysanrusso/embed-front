// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_session_summary.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CashSessionSummary _$CashSessionSummaryFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CashSessionSummary', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'open',
          'currency',
          'openedBy',
          'openedAt',
          'openingFloat',
        ],
      );
      final val = CashSessionSummary(
        id: $checkedConvert('id', (v) => v as String),
        open: $checkedConvert('open', (v) => v as bool),
        currency: $checkedConvert('currency', (v) => v as String),
        openedBy: $checkedConvert('openedBy', (v) => v as String),
        openedAt: $checkedConvert(
          'openedAt',
          (v) => DateTime.parse(v as String),
        ),
        openingFloat: $checkedConvert('openingFloat', (v) => v as num),
        closedBy: $checkedConvert('closedBy', (v) => v as String?),
        closedAt: $checkedConvert(
          'closedAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        expectedCash: $checkedConvert('expectedCash', (v) => v as num?),
        countedCash: $checkedConvert('countedCash', (v) => v as num?),
        difference: $checkedConvert('difference', (v) => v as num?),
        closingNotes: $checkedConvert('closingNotes', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$CashSessionSummaryToJson(CashSessionSummary instance) =>
    <String, dynamic>{
      'id': instance.id,
      'open': instance.open,
      'currency': instance.currency,
      'openedBy': instance.openedBy,
      'openedAt': instance.openedAt.toIso8601String(),
      'openingFloat': instance.openingFloat,
      'closedBy': ?instance.closedBy,
      'closedAt': ?instance.closedAt?.toIso8601String(),
      'expectedCash': ?instance.expectedCash,
      'countedCash': ?instance.countedCash,
      'difference': ?instance.difference,
      'closingNotes': ?instance.closingNotes,
    };
