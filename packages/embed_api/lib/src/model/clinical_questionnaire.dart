//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/questionnaire_state.dart';
import 'package:embed_api/src/model/questionnaire_answer.dart';
import 'package:json_annotation/json_annotation.dart';

part 'clinical_questionnaire.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ClinicalQuestionnaire {
  /// Returns a new [ClinicalQuestionnaire] instance.
  ClinicalQuestionnaire({

    required  this.state,

     this.answeredAt,

     this.validUntil,

    required  this.answers,
  });

  @JsonKey(
    
    name: r'state',
    required: true,
    includeIfNull: false,
  )


  final QuestionnaireState state;



  @JsonKey(
    
    name: r'answeredAt',
    required: false,
    includeIfNull: false,
  )


  final DateTime? answeredAt;



  @JsonKey(
    
    name: r'validUntil',
    required: false,
    includeIfNull: false,
  )


  final String? validUntil;



  @JsonKey(
    
    name: r'answers',
    required: true,
    includeIfNull: false,
  )


  final List<QuestionnaireAnswer> answers;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ClinicalQuestionnaire &&
      other.state == state &&
      other.answeredAt == answeredAt &&
      other.validUntil == validUntil &&
      other.answers == answers;

    @override
    int get hashCode =>
        state.hashCode +
        answeredAt.hashCode +
        validUntil.hashCode +
        answers.hashCode;

  factory ClinicalQuestionnaire.fromJson(Map<String, dynamic> json) => _$ClinicalQuestionnaireFromJson(json);

  Map<String, dynamic> toJson() => _$ClinicalQuestionnaireToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

