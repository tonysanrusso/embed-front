//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'branch_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BranchResponse {
  /// Returns a new [BranchResponse] instance.
  BranchResponse({

    required  this.id,

    required  this.name,

     this.address,

     this.phone,

     this.whatsapp,

    required  this.timezone,

    required  this.active,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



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



      /// Numero del WhatsApp Business del centro, con prefijo de pais
  @JsonKey(
    
    name: r'whatsapp',
    required: false,
    includeIfNull: false,
  )


  final String? whatsapp;



      /// Zona horaria IANA con la que se interpretan los horarios
  @JsonKey(
    
    name: r'timezone',
    required: true,
    includeIfNull: false,
  )


  final String timezone;



  @JsonKey(
    
    name: r'active',
    required: true,
    includeIfNull: false,
  )


  final bool active;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BranchResponse &&
      other.id == id &&
      other.name == name &&
      other.address == address &&
      other.phone == phone &&
      other.whatsapp == whatsapp &&
      other.timezone == timezone &&
      other.active == active;

    @override
    int get hashCode =>
        id.hashCode +
        name.hashCode +
        address.hashCode +
        phone.hashCode +
        whatsapp.hashCode +
        timezone.hashCode +
        active.hashCode;

  factory BranchResponse.fromJson(Map<String, dynamic> json) => _$BranchResponseFromJson(json);

  Map<String, dynamic> toJson() => _$BranchResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

