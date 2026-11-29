//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'pin_login_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PinLoginRequest {
  /// Returns a new [PinLoginRequest] instance.
  PinLoginRequest({

    required  this.employeeId,

    required  this.pin,
  });

      /// El empleado que ha elegido su nombre en la pantalla de PIN
  @JsonKey(
    
    name: r'employeeId',
    required: true,
    includeIfNull: false,
  )


  final String employeeId;



      /// De 4 a 6 digitos
  @JsonKey(
    
    name: r'pin',
    required: true,
    includeIfNull: false,
  )


  final String pin;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PinLoginRequest &&
      other.employeeId == employeeId &&
      other.pin == pin;

    @override
    int get hashCode =>
        employeeId.hashCode +
        pin.hashCode;

  factory PinLoginRequest.fromJson(Map<String, dynamic> json) => _$PinLoginRequestFromJson(json);

  Map<String, dynamic> toJson() => _$PinLoginRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

