//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'treatment_answers.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TreatmentAnswers {
  /// Returns a new [TreatmentAnswers] instance.
  TreatmentAnswers({

    required  this.lineId,

    required  this.answers,
  });

  @JsonKey(
    
    name: r'lineId',
    required: true,
    includeIfNull: false,
  )


  final String lineId;



  @JsonKey(
    
    name: r'answers',
    required: true,
    includeIfNull: false,
  )


  final Map<String, String> answers;





    @override
    bool operator ==(Object other) => identical(this, other) || other is TreatmentAnswers &&
      other.lineId == lineId &&
      other.answers == answers;

    @override
    int get hashCode =>
        lineId.hashCode +
        answers.hashCode;

  factory TreatmentAnswers.fromJson(Map<String, dynamic> json) => _$TreatmentAnswersFromJson(json);

  Map<String, dynamic> toJson() => _$TreatmentAnswersToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

