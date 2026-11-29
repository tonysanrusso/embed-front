//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/questionnaire_mode.dart';
import 'package:embed_api/src/model/treatment_questions.dart';
import 'package:embed_api/src/model/template_question.dart';
import 'package:json_annotation/json_annotation.dart';

part 'questionnaire_form.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class QuestionnaireForm {
  /// Returns a new [QuestionnaireForm] instance.
  QuestionnaireForm({

    required  this.mode,

     this.introduction,

    required  this.questions,

    required  this.previousAnswers,

    required  this.treatments,
  });

  @JsonKey(
    
    name: r'mode',
    required: true,
    includeIfNull: false,
  )


  final QuestionnaireMode mode;



  @JsonKey(
    
    name: r'introduction',
    required: false,
    includeIfNull: false,
  )


  final String? introduction;



      /// Las del cuestionario general del centro
  @JsonKey(
    
    name: r'questions',
    required: true,
    includeIfNull: false,
  )


  final List<TemplateQuestion> questions;



      /// Lo que respondio la ultima vez, por identificador de pregunta. En modo FULL sirve para precargarlo; en modo CONFIRM, para ensenarle lo que dijo antes de preguntarle si algo ha cambiado. Vacio si nunca lo ha rellenado. 
  @JsonKey(
    
    name: r'previousAnswers',
    required: true,
    includeIfNull: false,
  )


  final Map<String, String> previousAnswers;



  @JsonKey(
    
    name: r'treatments',
    required: true,
    includeIfNull: false,
  )


  final List<TreatmentQuestions> treatments;





    @override
    bool operator ==(Object other) => identical(this, other) || other is QuestionnaireForm &&
      other.mode == mode &&
      other.introduction == introduction &&
      other.questions == questions &&
      other.previousAnswers == previousAnswers &&
      other.treatments == treatments;

    @override
    int get hashCode =>
        mode.hashCode +
        introduction.hashCode +
        questions.hashCode +
        previousAnswers.hashCode +
        treatments.hashCode;

  factory QuestionnaireForm.fromJson(Map<String, dynamic> json) => _$QuestionnaireFormFromJson(json);

  Map<String, dynamic> toJson() => _$QuestionnaireFormToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

