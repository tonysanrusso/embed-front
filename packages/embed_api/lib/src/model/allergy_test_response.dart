//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'allergy_test_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AllergyTestResponse {
  /// Returns a new [AllergyTestResponse] instance.
  AllergyTestResponse({

    required  this.id,

    required  this.clientId,

    required  this.testedOn,

     this.substance,

    required  this.result,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'clientId',
    required: true,
    includeIfNull: false,
  )


  final String clientId;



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
    bool operator ==(Object other) => identical(this, other) || other is AllergyTestResponse &&
      other.id == id &&
      other.clientId == clientId &&
      other.testedOn == testedOn &&
      other.substance == substance &&
      other.result == result;

    @override
    int get hashCode =>
        id.hashCode +
        clientId.hashCode +
        testedOn.hashCode +
        substance.hashCode +
        result.hashCode;

  factory AllergyTestResponse.fromJson(Map<String, dynamic> json) => _$AllergyTestResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AllergyTestResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

