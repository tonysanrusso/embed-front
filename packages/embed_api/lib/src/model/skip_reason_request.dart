//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/flow_step_type.dart';
import 'package:json_annotation/json_annotation.dart';

part 'skip_reason_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SkipReasonRequest {
  /// Returns a new [SkipReasonRequest] instance.
  SkipReasonRequest({

     this.stepType,

    required  this.description,
  });

      /// Paso al que se ofrece. Sin el, vale para cualquiera.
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





    @override
    bool operator ==(Object other) => identical(this, other) || other is SkipReasonRequest &&
      other.stepType == stepType &&
      other.description == description;

    @override
    int get hashCode =>
        stepType.hashCode +
        description.hashCode;

  factory SkipReasonRequest.fromJson(Map<String, dynamic> json) => _$SkipReasonRequestFromJson(json);

  Map<String, dynamic> toJson() => _$SkipReasonRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

