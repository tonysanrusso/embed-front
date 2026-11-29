//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/report_unit.dart';
import 'package:json_annotation/json_annotation.dart';

part 'report_column.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ReportColumn {
  /// Returns a new [ReportColumn] instance.
  ReportColumn({

    required  this.key,

    required  this.label,

    required  this.unit,
  });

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





    @override
    bool operator ==(Object other) => identical(this, other) || other is ReportColumn &&
      other.key == key &&
      other.label == label &&
      other.unit == unit;

    @override
    int get hashCode =>
        key.hashCode +
        label.hashCode +
        unit.hashCode;

  factory ReportColumn.fromJson(Map<String, dynamic> json) => _$ReportColumnFromJson(json);

  Map<String, dynamic> toJson() => _$ReportColumnToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

