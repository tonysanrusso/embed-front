//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/flow_step_type.dart';
import 'package:json_annotation/json_annotation.dart';

part 'skip_reason_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SkipReasonResponse {
  /// Returns a new [SkipReasonResponse] instance.
  SkipReasonResponse({

    required  this.id,

     this.stepType,

    required  this.description,

    required  this.active,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'stepType',
    required: false,
    includeIfNull: false,
  )


  final FlowStepType? stepType;



  @JsonKey(
    
    name: r'description',
    required: true,
    includeIfNull: false,
  )


  final String description;



  @JsonKey(
    
    name: r'active',
    required: true,
    includeIfNull: false,
  )


  final bool active;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SkipReasonResponse &&
      other.id == id &&
      other.stepType == stepType &&
      other.description == description &&
      other.active == active;

    @override
    int get hashCode =>
        id.hashCode +
        stepType.hashCode +
        description.hashCode +
        active.hashCode;

  factory SkipReasonResponse.fromJson(Map<String, dynamic> json) => _$SkipReasonResponseFromJson(json);

  Map<String, dynamic> toJson() => _$SkipReasonResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

