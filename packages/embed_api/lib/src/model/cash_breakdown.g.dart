// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_breakdown.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CashBreakdown _$CashBreakdownFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CashBreakdown', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'openingFloat',
          'charged',
          'refunded',
          'movedIn',
          'movedOut',
        ],
      );
      final val = CashBreakdown(
        openingFloat: $checkedConvert('openingFloat', (v) => v as num),
        charged: $checkedConvert('charged', (v) => v as num),
        refunded: $checkedConvert('refunded', (v) => v as num),
        movedIn: $checkedConvert('movedIn', (v) => v as num),
        movedOut: $checkedConvert('movedOut', (v) => v as num),
      );
      return val;
    });

Map<String, dynamic> _$CashBreakdownToJson(CashBreakdown instance) =>
    <String, dynamic>{
      'openingFloat': instance.openingFloat,
      'charged': instance.charged,
      'refunded': instance.refunded,
      'movedIn': instance.movedIn,
      'movedOut': instance.movedOut,
    };
