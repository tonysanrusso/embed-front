//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/authorization_type.dart';
import 'package:embed_api/src/model/authorization_decision.dart';
import 'package:json_annotation/json_annotation.dart';

part 'client_authorization_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ClientAuthorizationResponse {
  /// Returns a new [ClientAuthorizationResponse] instance.
  ClientAuthorizationResponse({

    required  this.type,

    required  this.guardianRequired,

     this.decision,

     this.decidedAt,

     this.versionNumber,

     this.guardianName,

     this.guardianDocument,

    required  this.upToDate,

    required  this.pending,

     this.currentVersionNumber,

     this.text,
  });

  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final AuthorizationType type;



      /// La clienta es menor de edad: para apuntar su respuesta hacen falta el nombre y el documento de su madre, padre o tutor (sin ellos, `ERR-CLI-4226`). 
  @JsonKey(
    
    name: r'guardianRequired',
    required: true,
    includeIfNull: false,
  )


  final bool guardianRequired;



      /// Su ultima respuesta. Falta si nunca ha respondido.
  @JsonKey(
    
    name: r'decision',
    required: false,
    includeIfNull: false,
  )


  final AuthorizationDecision? decision;



  @JsonKey(
    
    name: r'decidedAt',
    required: false,
    includeIfNull: false,
  )


  final DateTime? decidedAt;



      /// Version del texto a la que respondio
  @JsonKey(
    
    name: r'versionNumber',
    required: false,
    includeIfNull: false,
  )


  final int? versionNumber;



  @JsonKey(
    
    name: r'guardianName',
    required: false,
    includeIfNull: false,
  )


  final String? guardianName;



  @JsonKey(
    
    name: r'guardianDocument',
    required: false,
    includeIfNull: false,
  )


  final String? guardianDocument;



      /// Su ultima respuesta fue a la version que hoy esta publicada
  @JsonKey(
    
    name: r'upToDate',
    required: true,
    includeIfNull: false,
  )


  final bool upToDate;



      /// Hay que preguntarle. La politica de privacidad, mientras no haya aceptado la version publicada; el resto, solo si nunca ha respondido. 
  @JsonKey(
    
    name: r'pending',
    required: true,
    includeIfNull: false,
  )


  final bool pending;



      /// Version publicada hoy. Falta si el centro no tiene publicado ese texto.
  @JsonKey(
    
    name: r'currentVersionNumber',
    required: false,
    includeIfNull: false,
  )


  final int? currentVersionNumber;



      /// El texto publicado, con sus campos automaticos ya rellenos, para presentarselo
  @JsonKey(
    
    name: r'text',
    required: false,
    includeIfNull: false,
  )


  final String? text;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ClientAuthorizationResponse &&
      other.type == type &&
      other.guardianRequired == guardianRequired &&
      other.decision == decision &&
      other.decidedAt == decidedAt &&
      other.versionNumber == versionNumber &&
      other.guardianName == guardianName &&
      other.guardianDocument == guardianDocument &&
      other.upToDate == upToDate &&
      other.pending == pending &&
      other.currentVersionNumber == currentVersionNumber &&
      other.text == text;

    @override
    int get hashCode =>
        type.hashCode +
        guardianRequired.hashCode +
        decision.hashCode +
        decidedAt.hashCode +
        versionNumber.hashCode +
        guardianName.hashCode +
        guardianDocument.hashCode +
        upToDate.hashCode +
        pending.hashCode +
        currentVersionNumber.hashCode +
        text.hashCode;

  factory ClientAuthorizationResponse.fromJson(Map<String, dynamic> json) => _$ClientAuthorizationResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ClientAuthorizationResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

