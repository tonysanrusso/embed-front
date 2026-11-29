//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'employee_pin_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class EmployeePinRequest {
  /// Returns a new [EmployeePinRequest] instance.
  EmployeePinRequest({

    required  this.pin,
  });

      /// De 4 a 6 digitos. Unico dentro del centro.
  @JsonKey(
    
    name: r'pin',
    required: true,
    includeIfNull: false,
  )


  final String pin;





    @override
    bool operator ==(Object other) => identical(this, other) || other is EmployeePinRequest &&
      other.pin == pin;

    @override
    int get hashCode =>
        pin.hashCode;

  factory EmployeePinRequest.fromJson(Map<String, dynamic> json) => _$EmployeePinRequestFromJson(json);

  Map<String, dynamic> toJson() => _$EmployeePinRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

