// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'branch_holiday_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BranchHolidayResponse _$BranchHolidayResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('BranchHolidayResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['holidayId', 'date', 'name', 'open']);
  final val = BranchHolidayResponse(
    holidayId: $checkedConvert('holidayId', (v) => v as String),
    date: $checkedConvert('date', (v) => v as String),
    name: $checkedConvert('name', (v) => v as String),
    open: $checkedConvert('open', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$BranchHolidayResponseToJson(
  BranchHolidayResponse instance,
) => <String, dynamic>{
  'holidayId': instance.holidayId,
  'date': instance.date,
  'name': instance.name,
  'open': instance.open,
};
