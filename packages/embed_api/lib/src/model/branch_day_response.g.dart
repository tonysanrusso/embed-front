// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'branch_day_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BranchDayResponse _$BranchDayResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('BranchDayResponse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['date', 'status', 'slots', 'ownHours'],
      );
      final val = BranchDayResponse(
        date: $checkedConvert('date', (v) => v as String),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(_$BranchDayStatusEnumMap, v),
        ),
        slots: $checkedConvert(
          'slots',
          (v) => (v as List<dynamic>)
              .map((e) => DayHoursSlot.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        ownHours: $checkedConvert('ownHours', (v) => v as bool),
        occasion: $checkedConvert('occasion', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$BranchDayResponseToJson(BranchDayResponse instance) =>
    <String, dynamic>{
      'date': instance.date,
      'status': _$BranchDayStatusEnumMap[instance.status]!,
      'slots': instance.slots.map((e) => e.toJson()).toList(),
      'ownHours': instance.ownHours,
      'occasion': ?instance.occasion,
    };

const _$BranchDayStatusEnumMap = {
  BranchDayStatus.OPEN: 'OPEN',
  BranchDayStatus.CLOSED: 'CLOSED',
  BranchDayStatus.CLOSURE: 'CLOSURE',
  BranchDayStatus.HOLIDAY: 'HOLIDAY',
};
