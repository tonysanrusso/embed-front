//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/employee_role.dart';
import 'package:json_annotation/json_annotation.dart';

part 'session_employee_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SessionEmployeeResponse {
  /// Returns a new [SessionEmployeeResponse] instance.
  SessionEmployeeResponse({

    required  this.id,

    required  this.centerId,

     this.deviceId,

    required  this.fullName,

     this.email,

    required  this.roles,

    required  this.clinicalPermission,

    required  this.schedulingPermission,

    required  this.chargingPermission,

    required  this.pinSet,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'centerId',
    required: true,
    includeIfNull: false,
  )


  final String centerId;



      /// Dispositivo desde el que ha entrado
  @JsonKey(
    
    name: r'deviceId',
    required: false,
    includeIfNull: false,
  )


  final String? deviceId;



  @JsonKey(
    
    name: r'fullName',
    required: true,
    includeIfNull: false,
  )


  final String fullName;



  @JsonKey(
    
    name: r'email',
    required: false,
    includeIfNull: false,
  )


  final String? email;



  @JsonKey(
    
    name: r'roles',
    required: true,
    includeIfNull: false,
  )


  final List<EmployeeRole> roles;



      /// Puede ver fichas clinicas, fotos y consentimientos
  @JsonKey(
    
    name: r'clinicalPermission',
    required: true,
    includeIfNull: false,
  )


  final bool clinicalPermission;



      /// Permiso expreso para que una profesional cree y mueva citas
  @JsonKey(
    
    name: r'schedulingPermission',
    required: true,
    includeIfNull: false,
  )


  final bool schedulingPermission;



      /// Permiso expreso para que quien atiende cobre las citas en las que trabaja
  @JsonKey(
    
    name: r'chargingPermission',
    required: true,
    includeIfNull: false,
  )


  final bool chargingPermission;



      /// Ya tiene PIN. Un administrador que entra con su cuenta puede no tenerlo todavia: se lo pone desde la app sin teclear uno actual (`changeOwnPin`). 
  @JsonKey(
    
    name: r'pinSet',
    required: true,
    includeIfNull: false,
  )


  final bool pinSet;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SessionEmployeeResponse &&
      other.id == id &&
      other.centerId == centerId &&
      other.deviceId == deviceId &&
      other.fullName == fullName &&
      other.email == email &&
      other.roles == roles &&
      other.clinicalPermission == clinicalPermission &&
      other.schedulingPermission == schedulingPermission &&
      other.chargingPermission == chargingPermission &&
      other.pinSet == pinSet;

    @override
    int get hashCode =>
        id.hashCode +
        centerId.hashCode +
        deviceId.hashCode +
        fullName.hashCode +
        email.hashCode +
        roles.hashCode +
        clinicalPermission.hashCode +
        schedulingPermission.hashCode +
        chargingPermission.hashCode +
        pinSet.hashCode;

  factory SessionEmployeeResponse.fromJson(Map<String, dynamic> json) => _$SessionEmployeeResponseFromJson(json);

  Map<String, dynamic> toJson() => _$SessionEmployeeResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

