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





    @override
    bool operator ==(Object other) => identical(this, other) || other is PlatformUserResponse &&
      other.id == id &&
      other.email == email &&
      other.fullName == fullName &&
      other.role == role;

    @override
    int get hashCode =>
        id.hashCode +
        email.hashCode +
        fullName.hashCode +
        role.hashCode;

  factory PlatformUserResponse.fromJson(Map<String, dynamic> json) => _$PlatformUserResponseFromJson(json);

  Map<String, dynamic> toJson() => _$PlatformUserResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

