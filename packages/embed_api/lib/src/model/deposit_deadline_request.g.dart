// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'deposit_deadline_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DepositDeadlineRequest _$DepositDeadlineRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('DepositDeadlineRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['dueAt']);
  final val = DepositDeadlineRequest(
    dueAt: $checkedConvert('dueAt', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$DepositDeadlineRequestToJson(
  DepositDeadlineRequest instance,
) => <String, dynamic>{'dueAt': instance.dueAt.toIso8601String()};
