// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReportResponse _$ReportResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ReportResponse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'block',
          'title',
          'period',
          'previous',
          'currency',
          'metrics',
          'tables',
        ],
      );
      final val = ReportResponse(
        block: $checkedConvert(
          'block',
          (v) => $enumDecode(_$ReportBlockEnumMap, v),
        ),
        title: $checkedConvert('title', (v) => v as String),
        period: $checkedConvert(
          'period',
          (v) => ReportPeriod.fromJson(v as Map<String, dynamic>),
        ),
        previous: $checkedConvert(
          'previous',
          (v) => ReportPeriod.fromJson(v as Map<String, dynamic>),
        ),
        currency: $checkedConvert('currency', (v) => v as String),
        metrics: $checkedConvert(
          'metrics',
          (v) => (v as List<dynamic>)
              .map((e) => ReportMetric.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        tables: $checkedConvert(
          'tables',
          (v) => (v as List<dynamic>)
              .map((e) => ReportTable.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ReportResponseToJson(ReportResponse instance) =>
    <String, dynamic>{
      'block': _$ReportBlockEnumMap[instance.block]!,
      'title': instance.title,
      'period': instance.period.toJson(),
      'previous': instance.previous.toJson(),
      'currency': instance.currency,
      'metrics': instance.metrics.map((e) => e.toJson()).toList(),
      'tables': instance.tables.map((e) => e.toJson()).toList(),
    };

const _$ReportBlockEnumMap = {
  ReportBlock.SALES: 'SALES',
  ReportBlock.PROFESSIONALS: 'PROFESSIONALS',
  ReportBlock.AGENDA: 'AGENDA',
  ReportBlock.CLIENTS: 'CLIENTS',
  ReportBlock.COMPLIANCE: 'COMPLIANCE',
  ReportBlock.CASH: 'CASH',
};
