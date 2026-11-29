//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/onboarding_step_response.dart';
import 'package:json_annotation/json_annotation.dart';

part 'onboarding_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class OnboardingResponse {
  /// Returns a new [OnboardingResponse] instance.
  OnboardingResponse({

    required  this.steps,

    required  this.completedPercent,

    required  this.readyToBook,
  });

  @JsonKey(
    
    name: r'steps',
    required: true,
    includeIfNull: false,
  )


  final List<OnboardingStepResponse> steps;



      /// Porcentaje de pasos hechos o saltados
          // minimum: 0
          // maximum: 100
  @JsonKey(
    
    name: r'completedPercent',
    required: true,
    includeIfNull: false,
  )


  final int completedPercent;



      /// El centro ya tiene el minimo para empezar a dar citas: horario, una cabina, un servicio que alguien del equipo hace y una profesional con turno. 
  @JsonKey(
    
    name: r'readyToBook',
    required: true,
    includeIfNull: false,
  )


  final bool readyToBook;





    @override
    bool operator ==(Object other) => identical(this, other) || other is OnboardingResponse &&
      other.steps == steps &&
      other.completedPercent == completedPercent &&
      other.readyToBook == readyToBook;

    @override
    int get hashCode =>
        steps.hashCode +
        completedPercent.hashCode +
        readyToBook.hashCode;

  factory OnboardingResponse.fromJson(Map<String, dynamic> json) => _$OnboardingResponseFromJson(json);

  Map<String, dynamic> toJson() => _$OnboardingResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

