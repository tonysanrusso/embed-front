//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'client_import_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ClientImportRequest {
  /// Returns a new [ClientImportRequest] instance.
  ClientImportRequest({

    required  this.fileName,

    required  this.content,
  });

      /// Nombre del archivo. Su extension dice como leerlo.
  @JsonKey(
    
    name: r'fileName',
    required: true,
    includeIfNull: false,
  )


  final String fileName;



      /// El archivo, en base64
  @JsonKey(
    
    name: r'content',
    required: true,
    includeIfNull: false,
  )


  final String content;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ClientImportRequest &&
      other.fileName == fileName &&
      other.content == content;

    @override
    int get hashCode =>
        fileName.hashCode +
        content.hashCode;

  factory ClientImportRequest.fromJson(Map<String, dynamic> json) => _$ClientImportRequestFromJson(json);

  Map<String, dynamic> toJson() => _$ClientImportRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

