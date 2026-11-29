//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/session_employee_response.dart';
import 'package:json_annotation/json_annotation.dart';

part 'session_token_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SessionTokenResponse {
  /// Returns a new [SessionTokenResponse] instance.
  SessionTokenResponse({

    required  this.accessToken,

    required  this.tokenType,

    required  this.expiresIn,

    required  this.employee,
  });

      /// Token de acceso de la app (JWT). Se envia en la cabecera Authorization de cada peticion.
  @JsonKey(
    
    name: r'accessToken',
    required: true,
    includeIfNull: false,
  )


  final String accessToken;



      /// Siempre Bearer
  @JsonKey(
    
    name: r'tokenType',
    required: true,
    includeIfNull: false,
  )


  final String tokenType;



      /// Segundos que faltan para que el token caduque
  @JsonKey(
    
    name: r'expiresIn',
    required: true,
    includeIfNull: false,
  )


  final int expiresIn;



  @JsonKey(
    
    name: r'employee',
    required: true,
    includeIfNull: false,
  )


  final SessionEmployeeResponse employee;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SessionTokenResponse &&
      other.accessToken == accessToken &&
      other.tokenType == tokenType &&
      other.expiresIn == expiresIn &&
      other.employee == employee;

    @override
    int get hashCode =>
        accessToken.hashCode +
        tokenType.hashCode +
        expiresIn.hashCode +
        employee.hashCode;

  factory SessionTokenResponse.fromJson(Map<String, dynamic> json) => _$SessionTokenResponseFromJson(json);

  Map<String, dynamic> toJson() => _$SessionTokenResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

