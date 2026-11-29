//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'administrator_invitation_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdministratorInvitationRequest {
  /// Returns a new [AdministratorInvitationRequest] instance.
  AdministratorInvitationRequest({

    required  this.email,
  });

      /// Email de acceso de un administrador activo de ese centro
  @JsonKey(
    
    name: r'email',
    required: true,
    includeIfNull: false,
  )


  final String email;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AdministratorInvitationRequest &&
      other.email == email;

    @override
    int get hashCode =>
        email.hashCode;

  factory AdministratorInvitationRequest.fromJson(Map<String, dynamic> json) => _$AdministratorInvitationRequestFromJson(json);

  Map<String, dynamic> toJson() => _$AdministratorInvitationRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

