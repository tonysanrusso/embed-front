//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'allergy_test_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AllergyTestRequest {
  /// Returns a new [AllergyTestRequest] instance.
  AllergyTestRequest({

    required  this.testedOn,

     this.substance,

    required  this.result,
  });

  @JsonKey(
    
    name: r'testedOn',
    required: true,
    includeIfNull: false,
  )


  final String testedOn;



  @JsonKey(
    
    name: r'substance',
    required: false,
    includeIfNull: false,
  )


  final String? substance;



  @JsonKey(
    
    name: r'result',
    required: true,
    includeIfNull: false,
  )


  final String result;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AllergyTestRequest &&
      other.testedOn == testedOn &&
      other.substance == substance &&
      other.result == result;

    @override
    int get hashCode =>
        testedOn.hashCode +
        substance.hashCode +
        result.hashCode;

  factory AllergyTestRequest.fromJson(Map<String, dynamic> json) => _$AllergyTestRequestFromJson(json);

  Map<String, dynamic> toJson() => _$AllergyTestRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

