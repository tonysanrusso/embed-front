//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_backoffice_api/src/model/platform_user_response.dart';
import 'package:json_annotation/json_annotation.dart';

part 'platform_user_invited_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PlatformUserInvitedResponse {
  /// Returns a new [PlatformUserInvitedResponse] instance.
  PlatformUserInvitedResponse({

    required  this.user,

    required  this.invitationSent,
  });

  @JsonKey(
    
    name: r'user',
    required: true,
    includeIfNull: false,
  )


  final PlatformUserResponse user;



      /// El email de la invitacion ha salido. Si no, la cuenta existe igualmente: el gestor de identidades no tiene su correo configurado o ha fallado. 
  @JsonKey(
    
    name: r'invitationSent',
    required: true,
    includeIfNull: false,
  )


  final bool invitationSent;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PlatformUserInvitedResponse &&
      other.user == user &&
      other.invitationSent == invitationSent;

    @override
    int get hashCode =>
        user.hashCode +
        invitationSent.hashCode;

  factory PlatformUserInvitedResponse.fromJson(Map<String, dynamic> json) => _$PlatformUserInvitedResponseFromJson(json);

  Map<String, dynamic> toJson() => _$PlatformUserInvitedResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

