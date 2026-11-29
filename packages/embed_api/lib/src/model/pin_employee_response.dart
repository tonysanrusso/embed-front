//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'pin_employee_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PinEmployeeResponse {
  /// Returns a new [PinEmployeeResponse] instance.
  PinEmployeeResponse({

    required  this.id,

    required  this.fullName,

     this.color,

    required  this.pinSet,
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



      /// Color con el que aparece en la agenda
  @JsonKey(
    
    name: r'color',
    required: false,
    includeIfNull: false,
  )


  final String? color;



      /// Tiene PIN. Sin el no puede entrar hasta que un administrador se lo ponga.
  @JsonKey(
    
    name: r'pinSet',
    required: true,
    includeIfNull: false,
  )


  final bool pinSet;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PinEmployeeResponse &&
      other.id == id &&
      other.fullName == fullName &&
      other.color == color &&
      other.pinSet == pinSet;

    @override
    int get hashCode =>
        id.hashCode +
        fullName.hashCode +
        color.hashCode +
        pinSet.hashCode;

  factory PinEmployeeResponse.fromJson(Map<String, dynamic> json) => _$PinEmployeeResponseFromJson(json);

  Map<String, dynamic> toJson() => _$PinEmployeeResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

