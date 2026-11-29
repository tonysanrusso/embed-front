//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/client_registration_level.dart';
import 'package:embed_api/src/model/client_tag_response.dart';
import 'package:json_annotation/json_annotation.dart';

part 'client_summary_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ClientSummaryResponse {
  /// Returns a new [ClientSummaryResponse] instance.
  ClientSummaryResponse({

    required  this.id,

    required  this.fullName,

    required  this.phone,

     this.email,

     this.identityDocumentNumber,

    required  this.registrationLevel,

    required  this.tags,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'fullName',
    required: true,
    includeIfNull: false,
  )


  final String fullName;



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



  @JsonKey(
    
    name: r'identityDocumentNumber',
    required: false,
    includeIfNull: false,
  )


  final String? identityDocumentNumber;



  @JsonKey(
    
    name: r'registrationLevel',
    required: true,
    includeIfNull: false,
  )


  final ClientRegistrationLevel registrationLevel;



      /// Sus etiquetas, por nombre, para reconocerla al buscarla
  @JsonKey(
    
    name: r'tags',
    required: true,
    includeIfNull: false,
  )


  final List<ClientTagResponse> tags;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ClientSummaryResponse &&
      other.id == id &&
      other.fullName == fullName &&
      other.phone == phone &&
      other.email == email &&
      other.identityDocumentNumber == identityDocumentNumber &&
      other.registrationLevel == registrationLevel &&
      other.tags == tags;

    @override
    int get hashCode =>
        id.hashCode +
        fullName.hashCode +
        phone.hashCode +
        email.hashCode +
        identityDocumentNumber.hashCode +
        registrationLevel.hashCode +
        tags.hashCode;

  factory ClientSummaryResponse.fromJson(Map<String, dynamic> json) => _$ClientSummaryResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ClientSummaryResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

