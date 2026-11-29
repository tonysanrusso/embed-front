//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/data_export_scope.dart';
import 'package:json_annotation/json_annotation.dart';

part 'data_export_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DataExportResponse {
  /// Returns a new [DataExportResponse] instance.
  DataExportResponse({

    required  this.id,

    required  this.scope,

     this.clientId,

     this.clientName,

    required  this.status,

    required  this.fileName,

    required  this.sizeBytes,

     this.fileSha256,

     this.availableUntil,

    required  this.requestedBy,

    required  this.requestedByName,

    required  this.requestedAt,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'scope',
    required: true,
    includeIfNull: false,
  )


  final DataExportScope scope;



      /// La clienta exportada. Solo si el ambito es CLIENT.
  @JsonKey(
    
    name: r'clientId',
    required: false,
    includeIfNull: false,
  )


  final String? clientId;



      /// Como se llama esa clienta. Solo si el ambito es CLIENT.
  @JsonKey(
    
    name: r'clientName',
    required: false,
    includeIfNull: false,
  )


  final String? clientName;



      /// PREPARING, el archivo se esta generando. READY, se puede descargar. FAILED, no se pudo generar: se pide otra. EXPIRED, paso su plazo y el archivo se borro. 
  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  )


  final DataExportResponseStatusEnum status;



  @JsonKey(
    
    name: r'fileName',
    required: true,
    includeIfNull: false,
  )


  final String fileName;



      /// 0 mientras no esta lista
  @JsonKey(
    
    name: r'sizeBytes',
    required: true,
    includeIfNull: false,
  )


  final int sizeBytes;



      /// Huella del archivo, para comprobar que no ha cambiado. Solo cuando esta lista.
  @JsonKey(
    
    name: r'fileSha256',
    required: false,
    includeIfNull: false,
  )


  final String? fileSha256;



      /// Hasta cuando se puede descargar. Solo cuando esta lista.
  @JsonKey(
    
    name: r'availableUntil',
    required: false,
    includeIfNull: false,
  )


  final DateTime? availableUntil;



  @JsonKey(
    
    name: r'requestedBy',
    required: true,
    includeIfNull: false,
  )


  final String requestedBy;



      /// Como se llama quien la pidio
  @JsonKey(
    
    name: r'requestedByName',
    required: true,
    includeIfNull: false,
  )


  final String requestedByName;



  @JsonKey(
    
    name: r'requestedAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime requestedAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is DataExportResponse &&
      other.id == id &&
      other.scope == scope &&
      other.clientId == clientId &&
      other.clientName == clientName &&
      other.status == status &&
      other.fileName == fileName &&
      other.sizeBytes == sizeBytes &&
      other.fileSha256 == fileSha256 &&
      other.availableUntil == availableUntil &&
      other.requestedBy == requestedBy &&
      other.requestedByName == requestedByName &&
      other.requestedAt == requestedAt;

    @override
    int get hashCode =>
        id.hashCode +
        scope.hashCode +
        clientId.hashCode +
        clientName.hashCode +
        status.hashCode +
        fileName.hashCode +
        sizeBytes.hashCode +
        fileSha256.hashCode +
        availableUntil.hashCode +
        requestedBy.hashCode +
        requestedByName.hashCode +
        requestedAt.hashCode;

  factory DataExportResponse.fromJson(Map<String, dynamic> json) => _$DataExportResponseFromJson(json);

  Map<String, dynamic> toJson() => _$DataExportResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// PREPARING, el archivo se esta generando. READY, se puede descargar. FAILED, no se pudo generar: se pide otra. EXPIRED, paso su plazo y el archivo se borro. 
enum DataExportResponseStatusEnum {
@JsonValue(r'PREPARING')
PREPARING(r'PREPARING'),
@JsonValue(r'READY')
READY(r'READY'),
@JsonValue(r'FAILED')
FAILED(r'FAILED'),
@JsonValue(r'EXPIRED')
EXPIRED(r'EXPIRED');

const DataExportResponseStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


