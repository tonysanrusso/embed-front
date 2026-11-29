// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'booking_rules.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BookingRules _$BookingRulesFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('BookingRules', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'slotMinutes',
      'lateCancellationHours',
      'depositHoldHours',
      'noShowRuleEnabled',
    ],
  );
  final val = BookingRules(
    slotMinutes: $checkedConvert('slotMinutes', (v) => (v as num).toInt()),
    lateCancellationHours: $checkedConvert(
      'lateCancellationHours',
      (v) => (v as num).toInt(),
    ),
    depositHoldHours: $checkedConvert(
      'depositHoldHours',
      (v) => (v as num).toInt(),
    ),
    noShowRuleEnabled: $checkedConvert('noShowRuleEnabled', (v) => v as bool),
    noShowRuleCount: $checkedConvert(
      'noShowRuleCount',
      (v) => (v as num?)?.toInt(),
    ),
    noShowRuleMonths: $checkedConvert(
      'noShowRuleMonths',
      (v) => (v as num?)?.toInt(),
    ),
    noShowDepositType: $checkedConvert(
      'noShowDepositType',
      (v) => $enumDecodeNullable(_$NoShowDepositTypeEnumMap, v),
    ),
    noShowDepositValue: $checkedConvert('noShowDepositValue', (v) => v as num?),
    remindersEnabled: $checkedConvert(
      'remindersEnabled',
      (v) => v as bool? ?? true,
    ),
    reminderSendTime: $checkedConvert(
      'reminderSendTime',
      (v) => v as String? ?? '10:00',
    ),
  );
  return val;
});

Map<String, dynamic> _$BookingRulesToJson(
  BookingRules instance,
) => <String, dynamic>{
  'slotMinutes': instance.slotMinutes,
  'lateCancellationHours': instance.lateCancellationHours,
  'depositHoldHours': instance.depositHoldHours,
  'noShowRuleEnabled': instance.noShowRuleEnabled,
  'noShowRuleCount': ?instance.noShowRuleCount,
  'noShowRuleMonths': ?instance.noShowRuleMonths,
  'noShowDepositType': ?_$NoShowDepositTypeEnumMap[instance.noShowDepositType],
  'noShowDepositValue': ?instance.noShowDepositValue,
  'remindersEnabled': ?instance.remindersEnabled,
  'reminderSendTime': ?instance.reminderSendTime,
};

const _$NoShowDepositTypeEnumMap = {
  NoShowDepositType.FIXED: 'FIXED',
  NoShowDepositType.PERCENT: 'PERCENT',
};
