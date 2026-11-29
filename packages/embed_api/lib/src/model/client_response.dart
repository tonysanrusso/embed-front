//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/client_registration_level.dart';
import 'package:embed_api/src/model/client_fiscal_data.dart';
import 'package:embed_api/src/model/client_tag_response.dart';
import 'package:embed_api/src/model/client_status.dart';
import 'package:json_annotation/json_annotation.dart';

part 'client_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ClientResponse {
  /// Returns a new [ClientResponse] instance.
  ClientResponse({

    required  this.id,

    required  this.registrationLevel,

    required  this.status,

     this.fullName,

     this.phone,

     this.email,

     this.identityDocumentType,

     this.identityDocumentNumber,

     this.birthDate,

     this.internalNotes,

    required  this.tags,

    required  this.fiscalData,

    required  this.createdAt,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'registrationLevel',
    required: true,
    includeIfNull: false,
  )


  final ClientRegistrationLevel registrationLevel;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  )


  final ClientStatus status;



      /// Falta en una ficha suprimida
  @JsonKey(
    
    name: r'fullName',
    required: false,
    includeIfNull: false,
  )


  final String? fullName;



  @JsonKey(
    
    name: r'phone',
    required: false,
    includeIfNull: false,
  )


  final String? phone;



  @JsonKey(
    
    name: r'email',
    required: false,
    includeIfNull: false,
  )


  final String? email;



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



  @JsonKey(
    
    name: r'internalNotes',
    required: false,
    includeIfNull: false,
  )


  final String? internalNotes;



  @JsonKey(
    
    name: r'tags',
    required: true,
    includeIfNull: false,
  )


  final List<ClientTagResponse> tags;



  @JsonKey(
    
    name: r'fiscalData',
    required: true,
    includeIfNull: false,
  )


  final List<ClientFiscalData> fiscalData;



  @JsonKey(
    
    name: r'createdAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime createdAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ClientResponse &&
      other.id == id &&
      other.registrationLevel == registrationLevel &&
      other.status == status &&
      other.fullName == fullName &&
      other.phone == phone &&
      other.email == email &&
      other.identityDocumentType == identityDocumentType &&
      other.identityDocumentNumber == identityDocumentNumber &&
      other.birthDate == birthDate &&
      other.internalNotes == internalNotes &&
      other.tags == tags &&
      other.fiscalData == fiscalData &&
      other.createdAt == createdAt;

    @override
    int get hashCode =>
        id.hashCode +
        registrationLevel.hashCode +
        status.hashCode +
        fullName.hashCode +
        phone.hashCode +
        email.hashCode +
        identityDocumentType.hashCode +
        identityDocumentNumber.hashCode +
        birthDate.hashCode +
        internalNotes.hashCode +
        tags.hashCode +
        fiscalData.hashCode +
        createdAt.hashCode;

  factory ClientResponse.fromJson(Map<String, dynamic> json) => _$ClientResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ClientResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

