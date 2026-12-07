//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/employee_role.dart';
import 'package:json_annotation/json_annotation.dart';

part 'employee_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class EmployeeResponse {
  /// Returns a new [EmployeeResponse] instance.
  EmployeeResponse({

    required  this.id,

    required  this.fullName,

    required  this.pinSet,

     this.identityDocumentType,

     this.identityDocumentNumber,

     this.phone,

     this.email,

     this.licenseNumber,

     this.levelId,

     this.color,

    required  this.roles,

    required  this.clinicalPermission,

    required  this.schedulingPermission,

    required  this.chargingPermission,

    required  this.active,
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



      /// Si ya tiene PIN. Sin el no puede entrar en la tablet.
  @JsonKey(
    
    name: r'pinSet',
    required: true,
    includeIfNull: false,
  )


  final bool pinSet;



  @JsonKey(
    
    name: r'identityDocumentType',
    required: false,
    includeIfNull: false,
  )


  final String? identityDocumentType;



  @JsonKey(
    
    name: r'identityDocumentNumber',
    required: false,
    includeIfNull: false,
  )


  final String? identityDocumentNumber;



  @JsonKey(
    
    name: r'phone',
    required: false,
    includeIfNull: false,
  )


  final String? phone;



  @JsonKey(
    
    name: r'email',
    required: false,
    includeIfNull: false,
  )


  final String? email;



  @JsonKey(
    
    name: r'licenseNumber',
    required: false,
    includeIfNull: false,
  )


  final String? licenseNumber;



      /// Nivel de la profesional, de los definidos por el centro
  @JsonKey(
    
    name: r'levelId',
    required: false,
    includeIfNull: false,
  )


  final String? levelId;



  @JsonKey(
    
    name: r'color',
    required: false,
    includeIfNull: false,
  )


  final String? color;



  @JsonKey(
    
    name: r'roles',
    required: true,
    includeIfNull: false,
  )


  final List<EmployeeRole> roles;



  @JsonKey(
    
    name: r'clinicalPermission',
    required: true,
    includeIfNull: false,
  )


  final bool clinicalPermission;



  @JsonKey(
    
    name: r'schedulingPermission',
    required: true,
    includeIfNull: false,
  )


  final bool schedulingPermission;



      /// Puede cobrar las citas en las que atiende, sin llevar la caja
  @JsonKey(
    
    name: r'chargingPermission',
    required: true,
    includeIfNull: false,
  )


  final bool chargingPermission;



  @JsonKey(
    
    name: r'active',
    required: true,
    includeIfNull: false,
  )


  final bool active;





    @override
    bool operator ==(Object other) => identical(this, other) || other is EmployeeResponse &&
      other.id == id &&
      other.fullName == fullName &&
      other.pinSet == pinSet &&
      other.identityDocumentType == identityDocumentType &&
      other.identityDocumentNumber == identityDocumentNumber &&
      other.phone == phone &&
      other.email == email &&
      other.licenseNumber == licenseNumber &&
      other.levelId == levelId &&
      other.color == color &&
      other.roles == roles &&
      other.clinicalPermission == clinicalPermission &&
      other.schedulingPermission == schedulingPermission &&
      other.chargingPermission == chargingPermission &&
      other.active == active;

    @override
    int get hashCode =>
        id.hashCode +
        fullName.hashCode +
        pinSet.hashCode +
        identityDocumentType.hashCode +
        identityDocumentNumber.hashCode +
        phone.hashCode +
        email.hashCode +
        licenseNumber.hashCode +
        levelId.hashCode +
        color.hashCode +
        roles.hashCode +
        clinicalPermission.hashCode +
        schedulingPermission.hashCode +
        chargingPermission.hashCode +
        active.hashCode;

  factory EmployeeResponse.fromJson(Map<String, dynamic> json) => _$EmployeeResponseFromJson(json);

  Map<String, dynamic> toJson() => _$EmployeeResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

