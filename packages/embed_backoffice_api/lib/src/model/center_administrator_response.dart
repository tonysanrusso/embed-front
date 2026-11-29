//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'center_administrator_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CenterAdministratorResponse {
  /// Returns a new [CenterAdministratorResponse] instance.
  CenterAdministratorResponse({

    required  this.employeeId,

    required  this.fullName,

    required  this.loginEmail,

    required  this.active,

    required  this.invitationPending,

     this.lastLoginAt,
  });

  @JsonKey(
    
    name: r'employeeId',
    required: true,
    includeIfNull: false,
  )


  final String employeeId;



  @JsonKey(
    
    name: r'fullName',
    required: true,
    includeIfNull: false,
  )


  final String fullName;



      /// El email con el que entra
  @JsonKey(
    
    name: r'loginEmail',
    required: true,
    includeIfNull: false,
  )


  final String loginEmail;



      /// En activo en el centro. Uno desactivado conserva su acceso, pero no puede entrar.
  @JsonKey(
    
    name: r'active',
    required: true,
    includeIfNull: false,
  )


  final bool active;



      /// Todavia no ha entrado con este email. Es lo unico en que se le puede reenviar la invitacion; vuelve a estar pendiente al cambiarle el email. 
  @JsonKey(
    
    name: r'invitationPending',
    required: true,
    includeIfNull: false,
  )


  final bool invitationPending;



      /// Cuando entro por ultima vez en la app, con su email o con su PIN. Falta si todavia no ha entrado nunca. 
  @JsonKey(
    
    name: r'lastLoginAt',
    required: false,
    includeIfNull: false,
  )


  final DateTime? lastLoginAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CenterAdministratorResponse &&
      other.employeeId == employeeId &&
      other.fullName == fullName &&
      other.loginEmail == loginEmail &&
      other.active == active &&
      other.invitationPending == invitationPending &&
      other.lastLoginAt == lastLoginAt;

    @override
    int get hashCode =>
        employeeId.hashCode +
        fullName.hashCode +
        loginEmail.hashCode +
        active.hashCode +
        invitationPending.hashCode +
        lastLoginAt.hashCode;

  factory CenterAdministratorResponse.fromJson(Map<String, dynamic> json) => _$CenterAdministratorResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CenterAdministratorResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

