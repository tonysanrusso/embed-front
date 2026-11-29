//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/report_block.dart';
import 'package:embed_api/src/model/report_table.dart';
import 'package:embed_api/src/model/report_metric.dart';
import 'package:embed_api/src/model/report_period.dart';
import 'package:json_annotation/json_annotation.dart';

part 'report_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ReportResponse {
  /// Returns a new [ReportResponse] instance.
  ReportResponse({

    required  this.block,

    required  this.title,

    required  this.period,

    required  this.previous,

    required  this.currency,

    required  this.metrics,

    required  this.tables,
  });

  @JsonKey(
    
    name: r'block',
    required: true,
    includeIfNull: false,
  )


  final ReportBlock block;



  @JsonKey(
    
    name: r'title',
    required: true,
    includeIfNull: false,
  )


  final String title;



  @JsonKey(
    
    name: r'period',
    required: true,
    includeIfNull: false,
  )


  final ReportPeriod period;



  @JsonKey(
    
    name: r'previous',
    required: true,
    includeIfNull: false,
  )


  final ReportPeriod previous;



      /// Moneda de los importes (ISO 4217)
  @JsonKey(
    
    name: r'currency',
    required: true,
    includeIfNull: false,
  )


  final String currency;



  @JsonKey(
    
    name: r'metrics',
    required: true,
    includeIfNull: false,
  )


  final List<ReportMetric> metrics;



  @JsonKey(
    
    name: r'tables',
    required: true,
    includeIfNull: false,
  )


  final List<ReportTable> tables;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ReportResponse &&
      other.block == block &&
      other.title == title &&
      other.period == period &&
      other.previous == previous &&
      other.currency == currency &&
      other.metrics == metrics &&
      other.tables == tables;

    @override
    int get hashCode =>
        block.hashCode +
        title.hashCode +
        period.hashCode +
        previous.hashCode +
        currency.hashCode +
        metrics.hashCode +
        tables.hashCode;

  factory ReportResponse.fromJson(Map<String, dynamic> json) => _$ReportResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ReportResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

