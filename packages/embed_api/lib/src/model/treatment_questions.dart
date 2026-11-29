//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/template_question.dart';
import 'package:json_annotation/json_annotation.dart';

part 'treatment_questions.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TreatmentQuestions {
  /// Returns a new [TreatmentQuestions] instance.
  TreatmentQuestions({

    required  this.lineId,

    required  this.serviceName,

    required  this.questions,
  });

  @JsonKey(
    
    name: r'lineId',
    required: true,
    includeIfNull: false,
  )


  final String lineId;



  @JsonKey(
    
    name: r'serviceName',
    required: true,
    includeIfNull: false,
  )


  final String serviceName;



  @JsonKey(
    
    name: r'questions',
    required: true,
    includeIfNull: false,
  )


  final List<TemplateQuestion> questions;





    @override
    bool operator ==(Object other) => identical(this, other) || other is TreatmentQuestions &&
      other.lineId == lineId &&
      other.serviceName == serviceName &&
      other.questions == questions;

    @override
    int get hashCode =>
        lineId.hashCode +
        serviceName.hashCode +
        questions.hashCode;

  factory TreatmentQuestions.fromJson(Map<String, dynamic> json) => _$TreatmentQuestionsFromJson(json);

  Map<String, dynamic> toJson() => _$TreatmentQuestionsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

