// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_rules.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CashRules _$CashRulesFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CashRules', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['discountLimitPercent', 'lateCancellationPolicy'],
      );
      final val = CashRules(
        discountLimitPercent: $checkedConvert(
          'discountLimitPercent',
          (v) => v as num,
        ),
        lateCancellationPolicy: $checkedConvert(
          'lateCancellationPolicy',
          (v) => $enumDecode(_$LateCancellationPolicyEnumMap, v),
        ),
        creditExpiryMonths: $checkedConvert(
          'creditExpiryMonths',
          (v) => (v as num?)?.toInt(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CashRulesToJson(CashRules instance) => <String, dynamic>{
  'discountLimitPercent': instance.discountLimitPercent,
  'lateCancellationPolicy':
      _$LateCancellationPolicyEnumMap[instance.lateCancellationPolicy]!,
  'creditExpiryMonths': ?instance.creditExpiryMonths,
};

const _$LateCancellationPolicyEnumMap = {
  LateCancellationPolicy.RETAIN: 'RETAIN',
  LateCancellationPolicy.CREDIT: 'CREDIT',
};
