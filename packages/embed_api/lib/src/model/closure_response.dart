//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'closure_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ClosureResponse {
  /// Returns a new [ClosureResponse] instance.
  ClosureResponse({

    required  this.id,

    required  this.startsOn,

    required  this.endsOn,

     this.reason,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'startsOn',
    required: true,
    includeIfNull: false,
  )


  final String startsOn;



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
    bool operator ==(Object other) => identical(this, other) || other is ClosureResponse &&
      other.id == id &&
      other.startsOn == startsOn &&
      other.endsOn == endsOn &&
      other.reason == reason;

    @override
    int get hashCode =>
        id.hashCode +
        startsOn.hashCode +
        endsOn.hashCode +
        reason.hashCode;

  factory ClosureResponse.fromJson(Map<String, dynamic> json) => _$ClosureResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ClosureResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

