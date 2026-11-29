//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/client_fiscal_data.dart';
import 'package:json_annotation/json_annotation.dart';

part 'client_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ClientRequest {
  /// Returns a new [ClientRequest] instance.
  ClientRequest({

    required  this.fullName,

    required  this.phone,

     this.email,

     this.identityDocumentType,

     this.identityDocumentNumber,

     this.birthDate,

     this.internalNotes,

     this.tagIds,

     this.fiscalData,
  });

  @JsonKey(
    
    name: r'fullName',
    required: true,
    includeIfNull: false,
  )


  final String fullName;



      /// Telefono con prefijo de pais, en formato E.164. Es el que usa WhatsApp.
  @JsonKey(
    
    name: r'phone',
    required: true,
    includeIfNull: false,
  )


  final String phone;



  @JsonKey(
    
    name: r'email',
    required: false,
    includeIfNull: false,
  )


  final String? email;



      /// Codigo del tipo de documento en el pais del centro. Va siempre junto con el numero.
  @JsonKey(
    
    name: r'identityDocumentType',
    required: false,
    includeIfNull: false,
  )


  final String? identityDocumentType;



  @JsonKey(
    
    name: r'identityDocumentNumber',
    required: false,
    includeIfNull: false,
  )


  final String? identityDocumentNumber;



  @JsonKey(
    
    name: r'birthDate',
    required: false,
    includeIfNull: false,
  )


  final String? birthDate;



      /// Notas del centro sobre la clienta. No son informacion clinica.
  @JsonKey(
    
    name: r'internalNotes',
    required: false,
    includeIfNull: false,
  )


  final String? internalNotes;



  @JsonKey(
    
    name: r'tagIds',
    required: false,
    includeIfNull: false,
  )


  final Set<String>? tagIds;



  @JsonKey(
    
    name: r'fiscalData',
    required: false,
    includeIfNull: false,
  )


  final List<ClientFiscalData>? fiscalData;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ClientRequest &&
      other.fullName == fullName &&
      other.phone == phone &&
      other.email == email &&
      other.identityDocumentType == identityDocumentType &&
      other.identityDocumentNumber == identityDocumentNumber &&
      other.birthDate == birthDate &&
      other.internalNotes == internalNotes &&
      other.tagIds == tagIds &&
      other.fiscalData == fiscalData;

    @override
    int get hashCode =>
        fullName.hashCode +
        phone.hashCode +
        email.hashCode +
        identityDocumentType.hashCode +
        identityDocumentNumber.hashCode +
        birthDate.hashCode +
        internalNotes.hashCode +
        tagIds.hashCode +
        fiscalData.hashCode;

  factory ClientRequest.fromJson(Map<String, dynamic> json) => _$ClientRequestFromJson(json);

  Map<String, dynamic> toJson() => _$ClientRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

