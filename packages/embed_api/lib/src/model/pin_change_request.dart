//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'pin_change_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PinChangeRequest {
  /// Returns a new [PinChangeRequest] instance.
  PinChangeRequest({

     this.currentPin,

    required  this.newPin,
  });

      /// El PIN que tiene ahora. Falta si aun no tiene ninguno.
  @JsonKey(
    
    name: r'currentPin',
    required: false,
    includeIfNull: false,
  )


  final String? currentPin;



      /// De 4 a 6 digitos
  @JsonKey(
    
    name: r'newPin',
    required: true,
    includeIfNull: false,
  )


  final String newPin;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PinChangeRequest &&
      other.currentPin == currentPin &&
      other.newPin == newPin;

    @override
    int get hashCode =>
        currentPin.hashCode +
        newPin.hashCode;

  factory PinChangeRequest.fromJson(Map<String, dynamic> json) => _$PinChangeRequestFromJson(json);

  Map<String, dynamic> toJson() => _$PinChangeRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

