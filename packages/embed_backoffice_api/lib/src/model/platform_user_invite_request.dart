//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_backoffice_api/src/model/platform_user_role.dart';
import 'package:json_annotation/json_annotation.dart';

part 'platform_user_invite_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PlatformUserInviteRequest {
  /// Returns a new [PlatformUserInviteRequest] instance.
  PlatformUserInviteRequest({

    required  this.email,

    required  this.fullName,

    required  this.role,
  });

      /// Con el que entrara. No distingue mayusculas.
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
    bool operator ==(Object other) => identical(this, other) || other is PlatformUserInviteRequest &&
      other.email == email &&
      other.fullName == fullName &&
      other.role == role;

    @override
    int get hashCode =>
        email.hashCode +
        fullName.hashCode +
        role.hashCode;

  factory PlatformUserInviteRequest.fromJson(Map<String, dynamic> json) => _$PlatformUserInviteRequestFromJson(json);

  Map<String, dynamic> toJson() => _$PlatformUserInviteRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

