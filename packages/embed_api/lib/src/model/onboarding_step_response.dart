//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/onboarding_step_status.dart';
import 'package:embed_api/src/model/onboarding_step.dart';
import 'package:json_annotation/json_annotation.dart';

part 'onboarding_step_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class OnboardingStepResponse {
  /// Returns a new [OnboardingStepResponse] instance.
  OnboardingStepResponse({

    required  this.step,

    required  this.status,

    required  this.minimum,

    required  this.derived,

    required  this.skippable,
  });

  @JsonKey(
    
    name: r'step',
    required: true,
    includeIfNull: false,
  )


  final OnboardingStep step;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  )


  final OnboardingStepStatus status;



      /// Es parte del minimo para empezar a dar citas
  @JsonKey(
    
    name: r'minimum',
    required: true,
    includeIfNull: false,
  )


  final bool minimum;



      /// Se da por hecho solo, cuando el centro ya tiene configurado lo que el paso pide. Los que no, se marcan a mano. 
  @JsonKey(
    
    name: r'derived',
    required: true,
    includeIfNull: false,
  )


  final bool derived;



  @JsonKey(
    
    name: r'skippable',
    required: true,
    includeIfNull: false,
  )


  final bool skippable;





    @override
    bool operator ==(Object other) => identical(this, other) || other is OnboardingStepResponse &&
      other.step == step &&
      other.status == status &&
      other.minimum == minimum &&
      other.derived == derived &&
      other.skippable == skippable;

    @override
    int get hashCode =>
        step.hashCode +
        status.hashCode +
        minimum.hashCode +
        derived.hashCode +
        skippable.hashCode;

  factory OnboardingStepResponse.fromJson(Map<String, dynamic> json) => _$OnboardingStepResponseFromJson(json);

  Map<String, dynamic> toJson() => _$OnboardingStepResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

