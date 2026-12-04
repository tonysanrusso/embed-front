// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_metric.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReportMetric _$ReportMetricFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ReportMetric', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'key',
          'label',
          'unit',
          'value',
          'previous',
          'headline',
        ],
      );
      final val = ReportMetric(
        key: $checkedConvert('key', (v) => v as String),
        label: $checkedConvert('label', (v) => v as String),
        unit: $checkedConvert(
          'unit',
          (v) => $enumDecode(_$ReportUnitEnumMap, v),
        ),
        value: $checkedConvert('value', (v) => v as num),
        previous: $checkedConvert('previous', (v) => v as num),
        headline: $checkedConvert('headline', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$ReportMetricToJson(ReportMetric instance) =>
    <String, dynamic>{
      'key': instance.key,
      'label': instance.label,
      'unit': _$ReportUnitEnumMap[instance.unit]!,
      'value': instance.value,
      'previous': instance.previous,
      'headline': instance.headline,
    };

const _$ReportUnitEnumMap = {
  ReportUnit.MONEY: 'MONEY',
  ReportUnit.COUNT: 'COUNT',
  ReportUnit.PERCENT: 'PERCENT',
  ReportUnit.HOURS: 'HOURS',
  ReportUnit.TEXT: 'TEXT',
};
