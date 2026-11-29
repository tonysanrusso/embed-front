// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_table.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReportTable _$ReportTableFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ReportTable', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['key', 'title', 'columns', 'rows']);
      final val = ReportTable(
        key: $checkedConvert('key', (v) => v as String),
        title: $checkedConvert('title', (v) => v as String),
        columns: $checkedConvert(
          'columns',
          (v) => (v as List<dynamic>)
              .map((e) => ReportColumn.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        rows: $checkedConvert(
          'rows',
          (v) => (v as List<dynamic>).map((e) => e as List<dynamic>).toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ReportTableToJson(ReportTable instance) =>
    <String, dynamic>{
      'key': instance.key,
      'title': instance.title,
      'columns': instance.columns.map((e) => e.toJson()).toList(),
      'rows': instance.rows,
    };
