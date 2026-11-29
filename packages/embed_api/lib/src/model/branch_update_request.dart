//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'branch_update_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BranchUpdateRequest {
  /// Returns a new [BranchUpdateRequest] instance.
  BranchUpdateRequest({

    required  this.name,

     this.address,

     this.phone,

     this.whatsapp,

    required  this.timezone,
  });

  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



      /// Sale en los recordatorios de cita (`{{center.address}}`).
  @JsonKey(
    
    name: r'address',
    required: false,
    includeIfNull: false,
  )


  final String? address;



  @JsonKey(
    
    name: r'phone',
    required: false,
    includeIfNull: false,
  )


  final String? phone;



      /// Numero del WhatsApp del centro, en formato E.164, con el prefijo del pais y sin espacios. Es el mismo formato que el telefono de un cliente. 
  @JsonKey(
    
    name: r'whatsapp',
    required: false,
    includeIfNull: false,
  )


  final String? whatsapp;



      /// Zona horaria IANA valida
  @JsonKey(
    
    name: r'timezone',
    required: true,
    includeIfNull: false,
  )


  final String timezone;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BranchUpdateRequest &&
      other.name == name &&
      other.address == address &&
      other.phone == phone &&
      other.whatsapp == whatsapp &&
      other.timezone == timezone;

    @override
    int get hashCode =>
        name.hashCode +
        address.hashCode +
        phone.hashCode +
        whatsapp.hashCode +
        timezone.hashCode;

  factory BranchUpdateRequest.fromJson(Map<String, dynamic> json) => _$BranchUpdateRequestFromJson(json);

  Map<String, dynamic> toJson() => _$BranchUpdateRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

