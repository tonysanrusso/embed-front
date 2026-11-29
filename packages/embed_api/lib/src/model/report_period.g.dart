// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_period.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReportPeriod _$ReportPeriodFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ReportPeriod', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['from', 'to']);
      final val = ReportPeriod(
        from: $checkedConvert('from', (v) => v as String),
        to: $checkedConvert('to', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$ReportPeriodToJson(ReportPeriod instance) =>
    <String, dynamic>{'from': instance.from, 'to': instance.to};
