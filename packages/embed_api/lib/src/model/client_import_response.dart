//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/client_import_row_response.dart';
import 'package:embed_api/src/model/client_import_status.dart';
import 'package:json_annotation/json_annotation.dart';

part 'client_import_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ClientImportResponse {
  /// Returns a new [ClientImportResponse] instance.
  ClientImportResponse({

    required  this.id,

    required  this.fileName,

    required  this.status,

    required  this.totalRows,

    required  this.validRows,

    required  this.duplicateRows,

    required  this.invalidRows,

     this.importedCount,

     this.importedAt,

    required  this.rows,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'fileName',
    required: true,
    includeIfNull: false,
  )


  final String fileName;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  )


  final ClientImportStatus status;



  @JsonKey(
    
    name: r'totalRows',
    required: true,
    includeIfNull: false,
  )


  final int totalRows;



      /// Filas que se pueden importar, incluidas las que parecen duplicadas
  @JsonKey(
    
    name: r'validRows',
    required: true,
    includeIfNull: false,
  )


  final int validRows;



      /// De las validas, las que parecen duplicadas
  @JsonKey(
    
    name: r'duplicateRows',
    required: true,
    includeIfNull: false,
  )


  final int duplicateRows;



  @JsonKey(
    
    name: r'invalidRows',
    required: true,
    includeIfNull: false,
  )


  final int invalidRows;



      /// Fichas que creo. Solo si ya se confirmo.
  @JsonKey(
    
    name: r'importedCount',
    required: false,
    includeIfNull: false,
  )


  final int? importedCount;



  @JsonKey(
    
    name: r'importedAt',
    required: false,
    includeIfNull: false,
  )


  final DateTime? importedAt;



      /// Las filas del archivo. Vacio si la importacion ya se confirmo.
  @JsonKey(
    
    name: r'rows',
    required: true,
    includeIfNull: false,
  )


  final List<ClientImportRowResponse> rows;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ClientImportResponse &&
      other.id == id &&
      other.fileName == fileName &&
      other.status == status &&
      other.totalRows == totalRows &&
      other.validRows == validRows &&
      other.duplicateRows == duplicateRows &&
      other.invalidRows == invalidRows &&
      other.importedCount == importedCount &&
      other.importedAt == importedAt &&
      other.rows == rows;

    @override
    int get hashCode =>
        id.hashCode +
        fileName.hashCode +
        status.hashCode +
        totalRows.hashCode +
        validRows.hashCode +
        duplicateRows.hashCode +
        invalidRows.hashCode +
        importedCount.hashCode +
        importedAt.hashCode +
        rows.hashCode;

  factory ClientImportResponse.fromJson(Map<String, dynamic> json) => _$ClientImportResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ClientImportResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

