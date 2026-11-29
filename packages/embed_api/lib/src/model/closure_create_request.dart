//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'closure_create_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ClosureCreateRequest {
  /// Returns a new [ClosureCreateRequest] instance.
  ClosureCreateRequest({

    required  this.startsOn,

    required  this.endsOn,

     this.reason,
  });

  @JsonKey(
    
    name: r'startsOn',
    required: true,
    includeIfNull: false,
  )


  final String startsOn;



      /// Ultimo dia cerrado, incluido. Igual o posterior a startsOn.
  @JsonKey(
    
    name: r'endsOn',
    required: true,
    includeIfNull: false,
  )


  final String endsOn;



  @JsonKey(
    
    name: r'reason',
    required: false,
    includeIfNull: false,
  )


  final String? reason;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ClosureCreateRequest &&
      other.startsOn == startsOn &&
      other.endsOn == endsOn &&
      other.reason == reason;

    @override
    int get hashCode =>
        startsOn.hashCode +
        endsOn.hashCode +
        reason.hashCode;

  factory ClosureCreateRequest.fromJson(Map<String, dynamic> json) => _$ClosureCreateRequestFromJson(json);

  Map<String, dynamic> toJson() => _$ClosureCreateRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

