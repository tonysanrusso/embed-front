//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/signed_document_type.dart';
import 'package:json_annotation/json_annotation.dart';

part 'signed_document_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SignedDocumentResponse {
  /// Returns a new [SignedDocumentResponse] instance.
  SignedDocumentResponse({

    required  this.id,

    required  this.clientId,

     this.appointmentId,

     this.lineId,

     this.serviceName,

    required  this.type,

    required  this.templateVersionId,

    required  this.signedAt,

    required  this.signerName,

     this.guardianName,

     this.guardianDocument,

     this.professionalId,

     this.professionalName,

     this.professionalLicense,

     this.professionalConfirmedAt,

    required  this.sealed_,

     this.validUntil,

     this.sealedAt,

     this.sha256,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'clientId',
    required: true,
    includeIfNull: false,
  )


  final String clientId;



  @JsonKey(
    
    name: r'appointmentId',
    required: false,
    includeIfNull: false,
  )


  final String? appointmentId;



      /// Servicio de la cita. Siempre en un consentimiento.
  @JsonKey(
    
    name: r'lineId',
    required: false,
    includeIfNull: false,
  )


  final String? lineId;



      /// El servicio de esa linea, en la lista de lo firmado por la clienta
  @JsonKey(
    
    name: r'serviceName',
    required: false,
    includeIfNull: false,
  )


  final String? serviceName;



  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final SignedDocumentType type;



      /// La version exacta de la plantilla que se firmo
  @JsonKey(
    
    name: r'templateVersionId',
    required: true,
    includeIfNull: false,
  )


  final String templateVersionId;



  @JsonKey(
    
    name: r'signedAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime signedAt;



  @JsonKey(
    
    name: r'signerName',
    required: true,
    includeIfNull: false,
  )


  final String signerName;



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



      /// Profesional que lo confirmo con su PIN al iniciar el servicio
  @JsonKey(
    
    name: r'professionalId',
    required: false,
    includeIfNull: false,
  )


  final String? professionalId;



  @JsonKey(
    
    name: r'professionalName',
    required: false,
    includeIfNull: false,
  )


  final String? professionalName;



      /// Su numero de colegiatura en ese momento
  @JsonKey(
    
    name: r'professionalLicense',
    required: false,
    includeIfNull: false,
  )


  final String? professionalLicense;



  @JsonKey(
    
    name: r'professionalConfirmedAt',
    required: false,
    includeIfNull: false,
  )


  final DateTime? professionalConfirmedAt;



      /// Esta cerrado, con su PDF guardado - ya no admite cambios
  @JsonKey(
    
    name: r'sealed',
    required: true,
    includeIfNull: false,
  )


  final bool sealed_;



      /// Solo en la lista de lo firmado, y en un consentimiento cerrado que vale para mas citas que la suya: ultimo dia en que evita volver a firmarlo para ese servicio, en la fecha local de la sede. Puede haber pasado: entonces ha caducado. Falta si el documento se firma en cada cita, si lo que se firmo era otro texto que el publicado hoy, o si lo firmo su tutor y ya es mayor de edad. 
  @JsonKey(
    
    name: r'validUntil',
    required: false,
    includeIfNull: false,
  )


  final String? validUntil;



  @JsonKey(
    
    name: r'sealedAt',
    required: false,
    includeIfNull: false,
  )


  final DateTime? sealedAt;



      /// Huella del archivo, para comprobar que no ha cambiado
  @JsonKey(
    
    name: r'sha256',
    required: false,
    includeIfNull: false,
  )


  final String? sha256;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SignedDocumentResponse &&
      other.id == id &&
      other.clientId == clientId &&
      other.appointmentId == appointmentId &&
      other.lineId == lineId &&
      other.serviceName == serviceName &&
      other.type == type &&
      other.templateVersionId == templateVersionId &&
      other.signedAt == signedAt &&
      other.signerName == signerName &&
      other.guardianName == guardianName &&
      other.guardianDocument == guardianDocument &&
      other.professionalId == professionalId &&
      other.professionalName == professionalName &&
      other.professionalLicense == professionalLicense &&
      other.professionalConfirmedAt == professionalConfirmedAt &&
      other.sealed_ == sealed_ &&
      other.validUntil == validUntil &&
      other.sealedAt == sealedAt &&
      other.sha256 == sha256;

    @override
    int get hashCode =>
        id.hashCode +
        clientId.hashCode +
        appointmentId.hashCode +
        lineId.hashCode +
        serviceName.hashCode +
        type.hashCode +
        templateVersionId.hashCode +
        signedAt.hashCode +
        signerName.hashCode +
        guardianName.hashCode +
        guardianDocument.hashCode +
        professionalId.hashCode +
        professionalName.hashCode +
        professionalLicense.hashCode +
        professionalConfirmedAt.hashCode +
        sealed_.hashCode +
        validUntil.hashCode +
        sealedAt.hashCode +
        sha256.hashCode;

  factory SignedDocumentResponse.fromJson(Map<String, dynamic> json) => _$SignedDocumentResponseFromJson(json);

  Map<String, dynamic> toJson() => _$SignedDocumentResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

