//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/report_unit.dart';
import 'package:json_annotation/json_annotation.dart';

part 'report_metric.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ReportMetric {
  /// Returns a new [ReportMetric] instance.
  ReportMetric({

    required  this.key,

    required  this.label,

    required  this.unit,

    required  this.value,

    required  this.previous,
  });

      /// Identifica la cifra y no cambia. La app puede usarla para traducir o pintar.
  @JsonKey(
    
    name: r'key',
    required: true,
    includeIfNull: false,
  )


  final String key;



  @JsonKey(
    
    name: r'label',
    required: true,
    includeIfNull: false,
  )


  final String label;



  @JsonKey(
    
    name: r'unit',
    required: true,
    includeIfNull: false,
  )


  final ReportUnit unit;



  @JsonKey(
    
    name: r'value',
    required: true,
    includeIfNull: false,
  )


  final num value;



      /// La misma cifra en el periodo anterior
  @JsonKey(
    
    name: r'previous',
    required: true,
    includeIfNull: false,
  )


  final num previous;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ReportMetric &&
      other.key == key &&
      other.label == label &&
      other.unit == unit &&
      other.value == value &&
      other.previous == previous;

    @override
    int get hashCode =>
        key.hashCode +
        label.hashCode +
        unit.hashCode +
        value.hashCode +
        previous.hashCode;

  factory ReportMetric.fromJson(Map<String, dynamic> json) => _$ReportMetricFromJson(json);

  Map<String, dynamic> toJson() => _$ReportMetricToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

