//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/pin_employee_response.dart';
import 'package:json_annotation/json_annotation.dart';

part 'pin_screen_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PinScreenResponse {
  /// Returns a new [PinScreenResponse] instance.
  PinScreenResponse({

    required  this.centerName,

    required  this.employees,
  });

      /// Nombre comercial del centro al que esta vinculado el dispositivo
  @JsonKey(
    
    name: r'centerName',
    required: true,
    includeIfNull: false,
  )


  final String centerName;



      /// Los empleados activos del centro, por nombre
  @JsonKey(
    
    name: r'employees',
    required: true,
    includeIfNull: false,
  )


  final List<PinEmployeeResponse> employees;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PinScreenResponse &&
      other.centerName == centerName &&
      other.employees == employees;

    @override
    int get hashCode =>
        centerName.hashCode +
        employees.hashCode;

  factory PinScreenResponse.fromJson(Map<String, dynamic> json) => _$PinScreenResponseFromJson(json);

  Map<String, dynamic> toJson() => _$PinScreenResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

