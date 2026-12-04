//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/questionnaire_answer.dart';
import 'package:embed_api/src/model/questionnaire_answers_kind.dart';
import 'package:json_annotation/json_annotation.dart';

part 'visit_answers_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class VisitAnswersResponse {
  /// Returns a new [VisitAnswersResponse] instance.
  VisitAnswersResponse({

    required  this.appointmentId,

     this.lineId,

    required  this.kind,

    required  this.answeredAt,

    required  this.answers,
  });

  @JsonKey(
    
    name: r'appointmentId',
    required: true,
    includeIfNull: false,
  )


  final String appointmentId;



      /// El servicio de la cita, en las preguntas de un tratamiento
  @JsonKey(
    
    name: r'lineId',
    required: false,
    includeIfNull: false,
  )


  final String? lineId;



  @JsonKey(
    
    name: r'kind',
    required: true,
    includeIfNull: false,
  )


  final QuestionnaireAnswersKind kind;



  @JsonKey(
    
    name: r'answeredAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime answeredAt;



  @JsonKey(
    
    name: r'answers',
    required: true,
    includeIfNull: false,
  )


  final List<QuestionnaireAnswer> answers;





    @override
    bool operator ==(Object other) => identical(this, other) || other is VisitAnswersResponse &&
      other.appointmentId == appointmentId &&
      other.lineId == lineId &&
      other.kind == kind &&
      other.answeredAt == answeredAt &&
      other.answers == answers;

    @override
    int get hashCode =>
        appointmentId.hashCode +
        lineId.hashCode +
        kind.hashCode +
        answeredAt.hashCode +
        answers.hashCode;

  factory VisitAnswersResponse.fromJson(Map<String, dynamic> json) => _$VisitAnswersResponseFromJson(json);

  Map<String, dynamic> toJson() => _$VisitAnswersResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

