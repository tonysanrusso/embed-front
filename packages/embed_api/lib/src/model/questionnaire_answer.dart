//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'questionnaire_answer.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class QuestionnaireAnswer {
  /// Returns a new [QuestionnaireAnswer] instance.
  QuestionnaireAnswer({

    required  this.questionId,

    required  this.question,

    required  this.answer,

    required  this.alert,
  });

  @JsonKey(
    
    name: r'questionId',
    required: true,
    includeIfNull: false,
  )


  final String questionId;



  @JsonKey(
    
    name: r'question',
    required: true,
    includeIfNull: false,
  )


  final String question;



  @JsonKey(
    
    name: r'answer',
    required: true,
    includeIfNull: false,
  )


  final String answer;



      /// La respuesta esta marcada como alerta
  @JsonKey(
    
    name: r'alert',
    required: true,
    includeIfNull: false,
  )


  final bool alert;





    @override
    bool operator ==(Object other) => identical(this, other) || other is QuestionnaireAnswer &&
      other.questionId == questionId &&
      other.question == question &&
      other.answer == answer &&
      other.alert == alert;

    @override
    int get hashCode =>
        questionId.hashCode +
        question.hashCode +
        answer.hashCode +
        alert.hashCode;

  factory QuestionnaireAnswer.fromJson(Map<String, dynamic> json) => _$QuestionnaireAnswerFromJson(json);

  Map<String, dynamic> toJson() => _$QuestionnaireAnswerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

