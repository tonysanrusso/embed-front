//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/report_column.dart';
import 'package:json_annotation/json_annotation.dart';

part 'report_table.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ReportTable {
  /// Returns a new [ReportTable] instance.
  ReportTable({

    required  this.key,

    required  this.title,

    required  this.columns,

    required  this.rows,
  });

  @JsonKey(
    
    name: r'key',
    required: true,
    includeIfNull: false,
  )


  final String key;



  @JsonKey(
    
    name: r'title',
    required: true,
    includeIfNull: false,
  )


  final String title;



  @JsonKey(
    
    name: r'columns',
    required: true,
    includeIfNull: false,
  )


  final List<ReportColumn> columns;



      /// Cada fila lleva una celda por columna, en su orden. Una celda es un texto, un numero o null.
  @JsonKey(
    
    name: r'rows',
    required: true,
    includeIfNull: false,
  )


  final List<List<Object?>> rows;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ReportTable &&
      other.key == key &&
      other.title == title &&
      other.columns == columns &&
      other.rows == rows;

    @override
    int get hashCode =>
        key.hashCode +
        title.hashCode +
        columns.hashCode +
        rows.hashCode;

  factory ReportTable.fromJson(Map<String, dynamic> json) => _$ReportTableFromJson(json);

  Map<String, dynamic> toJson() => _$ReportTableToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

