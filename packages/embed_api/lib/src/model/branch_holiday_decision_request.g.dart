// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'branch_holiday_decision_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BranchHolidayDecisionRequest _$BranchHolidayDecisionRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('BranchHolidayDecisionRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['open']);
  final val = BranchHolidayDecisionRequest(
    open: $checkedConvert('open', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$BranchHolidayDecisionRequestToJson(
  BranchHolidayDecisionRequest instance,
) => <String, dynamic>{'open': instance.open};
