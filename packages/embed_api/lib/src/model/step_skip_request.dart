//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'step_skip_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class StepSkipRequest {
  /// Returns a new [StepSkipRequest] instance.
  StepSkipRequest({

     this.reasonId,

     this.reasonText,
  });

  @JsonKey(
    
    name: r'reasonId',
    required: false,
    includeIfNull: false,
  )


  final String? reasonId;



  @JsonKey(
    
    name: r'reasonText',
    required: false,
    includeIfNull: false,
  )


  final String? reasonText;





    @override
    bool operator ==(Object other) => identical(this, other) || other is StepSkipRequest &&
      other.reasonId == reasonId &&
      other.reasonText == reasonText;

    @override
    int get hashCode =>
        reasonId.hashCode +
        reasonText.hashCode;

  factory StepSkipRequest.fromJson(Map<String, dynamic> json) => _$StepSkipRequestFromJson(json);

  Map<String, dynamic> toJson() => _$StepSkipRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

