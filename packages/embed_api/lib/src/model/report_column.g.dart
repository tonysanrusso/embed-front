// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_column.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReportColumn _$ReportColumnFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ReportColumn', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['key', 'label', 'unit']);
      final val = ReportColumn(
        key: $checkedConvert('key', (v) => v as String),
        label: $checkedConvert('label', (v) => v as String),
        unit: $checkedConvert(
          'unit',
          (v) => $enumDecode(_$ReportUnitEnumMap, v),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ReportColumnToJson(ReportColumn instance) =>
    <String, dynamic>{
      'key': instance.key,
      'label': instance.label,
      'unit': _$ReportUnitEnumMap[instance.unit]!,
    };

const _$ReportUnitEnumMap = {
  ReportUnit.MONEY: 'MONEY',
  ReportUnit.COUNT: 'COUNT',
  ReportUnit.PERCENT: 'PERCENT',
  ReportUnit.HOURS: 'HOURS',
  ReportUnit.TEXT: 'TEXT',
};
