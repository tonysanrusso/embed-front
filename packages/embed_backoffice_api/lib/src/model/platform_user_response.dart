//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_backoffice_api/src/model/platform_user_role.dart';
import 'package:json_annotation/json_annotation.dart';

part 'platform_user_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PlatformUserResponse {
  /// Returns a new [PlatformUserResponse] instance.
  PlatformUserResponse({

    required  this.id,

    required  this.email,

    required  this.fullName,

    required  this.role,

    required  this.active,

     this.lastLoginAt,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'email',
    required: true,
    includeIfNull: false,
  )


  final String email;



  @JsonKey(
    
    name: r'fullName',
    required: true,
    includeIfNull: false,
  )


  final String fullName;



  @JsonKey(
    
    name: r'role',
    required: true,
    includeIfNull: false,
  )


  final PlatformUserRole role;



      /// Tiene acceso al panel
  @JsonKey(
    
    name: r'active',
    required: true,
    includeIfNull: false,
  )


  final bool active;



      /// Cuando entro por ultima vez. No viene si todavia no ha entrado nunca.
  @JsonKey(
    
    name: r'lastLoginAt',
    required: false,
    includeIfNull: false,
  )


  final DateTime? lastLoginAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PlatformUserResponse &&
      other.id == id &&
      other.email == email &&
      other.fullName == fullName &&
      other.role == role &&
      other.active == active &&
      other.lastLoginAt == lastLoginAt;

    @override
    int get hashCode =>
        id.hashCode +
        email.hashCode +
        fullName.hashCode +
        role.hashCode +
        active.hashCode +
        lastLoginAt.hashCode;

  factory PlatformUserResponse.fromJson(Map<String, dynamic> json) => _$PlatformUserResponseFromJson(json);

  Map<String, dynamic> toJson() => _$PlatformUserResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

