//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/guardian_signature.dart';
import 'package:embed_api/src/model/treatment_answers.dart';
import 'package:json_annotation/json_annotation.dart';

part 'health_questionnaire_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class HealthQuestionnaireRequest {
  /// Returns a new [HealthQuestionnaireRequest] instance.
  HealthQuestionnaireRequest({

     this.noChanges = false,

     this.answers,

     this.treatments,

     this.signature,

     this.guardian,
  });

      /// Confirma que nada ha cambiado desde su ultima visita. Solo vale en modo CONFIRM.
  @JsonKey(
    defaultValue: false,
    name: r'noChanges',
    required: false,
    includeIfNull: false,
  )


  final bool? noChanges;



      /// Respuestas al cuestionario general, cuando lo rellena entero
  @JsonKey(
    
    name: r'answers',
    required: false,
    includeIfNull: false,
  )


  final Map<String, String>? answers;



  @JsonKey(
    
    name: r'treatments',
    required: false,
    includeIfNull: false,
  )


  final List<TreatmentAnswers>? treatments;



      /// Firma de la clienta. Obligatoria cuando rellena el cuestionario entero.
  @JsonKey(
    
    name: r'signature',
    required: false,
    includeIfNull: false,
  )


  final String? signature;



  @JsonKey(
    
    name: r'guardian',
    required: false,
    includeIfNull: false,
  )


  final GuardianSignature? guardian;





    @override
    bool operator ==(Object other) => identical(this, other) || other is HealthQuestionnaireRequest &&
      other.noChanges == noChanges &&
      other.answers == answers &&
      other.treatments == treatments &&
      other.signature == signature &&
      other.guardian == guardian;

    @override
    int get hashCode =>
        noChanges.hashCode +
        answers.hashCode +
        treatments.hashCode +
        signature.hashCode +
        guardian.hashCode;

  factory HealthQuestionnaireRequest.fromJson(Map<String, dynamic> json) => _$HealthQuestionnaireRequestFromJson(json);

  Map<String, dynamic> toJson() => _$HealthQuestionnaireRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

