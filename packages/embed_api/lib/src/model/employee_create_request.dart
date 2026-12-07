//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/employee_role.dart';
import 'package:json_annotation/json_annotation.dart';

part 'employee_create_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class EmployeeCreateRequest {
  /// Returns a new [EmployeeCreateRequest] instance.
  EmployeeCreateRequest({

    required  this.fullName,

     this.identityDocumentType,

     this.identityDocumentNumber,

     this.phone,

     this.email,

     this.licenseNumber,

     this.levelId,

     this.color,

    required  this.roles,

     this.clinicalPermission,

     this.schedulingPermission = false,

     this.chargingPermission = false,
  });

  @JsonKey(
    
    name: r'fullName',
    required: true,
    includeIfNull: false,
  )


  final String fullName;



      /// Codigo de un tipo de documento de persona del pais del centro. Va siempre junto al numero.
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



      /// Con prefijo de pais
  @JsonKey(
    
    name: r'phone',
    required: false,
    includeIfNull: false,
  )


  final String? phone;



      /// Obligatorio si tiene el rol ADMIN
  @JsonKey(
    
    name: r'email',
    required: false,
    includeIfNull: false,
  )


  final String? email;



      /// Numero de colegiatura, si es profesional de salud colegiada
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



      /// Color con el que aparece en la agenda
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


  final Set<EmployeeRole> roles;



      /// Si falta, lo tienen las profesionales y nadie mas
  @JsonKey(
    
    name: r'clinicalPermission',
    required: false,
    includeIfNull: false,
  )


  final bool? clinicalPermission;



      /// Permiso expreso para que una profesional cree y mueva citas
  @JsonKey(
    defaultValue: false,
    name: r'schedulingPermission',
    required: false,
    includeIfNull: false,
  )


  final bool? schedulingPermission;



      /// Permiso expreso para que quien atiende cobre las citas en las que trabaja, sin llevar la caja. Recepcion y administracion ya cobran: en ellas no cambia nada. 
  @JsonKey(
    defaultValue: false,
    name: r'chargingPermission',
    required: false,
    includeIfNull: false,
  )


  final bool? chargingPermission;





    @override
    bool operator ==(Object other) => identical(this, other) || other is EmployeeCreateRequest &&
      other.fullName == fullName &&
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
      other.chargingPermission == chargingPermission;

    @override
    int get hashCode =>
        fullName.hashCode +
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
        chargingPermission.hashCode;

  factory EmployeeCreateRequest.fromJson(Map<String, dynamic> json) => _$EmployeeCreateRequestFromJson(json);

  Map<String, dynamic> toJson() => _$EmployeeCreateRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

