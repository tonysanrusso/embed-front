//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/onboarding_step_status.dart';
import 'package:json_annotation/json_annotation.dart';

part 'onboarding_step_mark_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class OnboardingStepMarkRequest {
  /// Returns a new [OnboardingStepMarkRequest] instance.
  OnboardingStepMarkRequest({

    required  this.status,
  });

  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  )


  final OnboardingStepStatus status;





    @override
    bool operator ==(Object other) => identical(this, other) || other is OnboardingStepMarkRequest &&
      other.status == status;

    @override
    int get hashCode =>
        status.hashCode;

  factory OnboardingStepMarkRequest.fromJson(Map<String, dynamic> json) => _$OnboardingStepMarkRequestFromJson(json);

  Map<String, dynamic> toJson() => _$OnboardingStepMarkRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

