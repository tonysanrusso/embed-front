//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'client_document_type_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ClientDocumentTypeResponse {
  /// Returns a new [ClientDocumentTypeResponse] instance.
  ClientDocumentTypeResponse({

    required  this.code,

    required  this.name,

    required  this.digitsOnly,
  });

      /// El que se envia en `identityDocumentType`
  @JsonKey(
    
    name: r'code',
    required: true,
    includeIfNull: false,
  )


  final String code;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



      /// Su numero se escribe solo con cifras, y la app puede ofrecer el teclado numerico
  @JsonKey(
    
    name: r'digitsOnly',
    required: true,
    includeIfNull: false,
  )


  final bool digitsOnly;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ClientDocumentTypeResponse &&
      other.code == code &&
      other.name == name &&
      other.digitsOnly == digitsOnly;

    @override
    int get hashCode =>
        code.hashCode +
        name.hashCode +
        digitsOnly.hashCode;

  factory ClientDocumentTypeResponse.fromJson(Map<String, dynamic> json) => _$ClientDocumentTypeResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ClientDocumentTypeResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

