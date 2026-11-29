//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/questionnaire_state.dart';
import 'package:json_annotation/json_annotation.dart';

part 'clinical_summary_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ClinicalSummaryResponse {
  /// Returns a new [ClinicalSummaryResponse] instance.
  ClinicalSummaryResponse({

    required  this.clientId,

    required  this.questionnaire,

    required  this.hasAlerts,
  });

  @JsonKey(
    
    name: r'clientId',
    required: true,
    includeIfNull: false,
  )


  final String clientId;



  @JsonKey(
    
    name: r'questionnaire',
    required: true,
    includeIfNull: false,
  )


  final QuestionnaireState questionnaire;



  @JsonKey(
    
    name: r'hasAlerts',
    required: true,
    includeIfNull: false,
  )


  final bool hasAlerts;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ClinicalSummaryResponse &&
      other.clientId == clientId &&
      other.questionnaire == questionnaire &&
      other.hasAlerts == hasAlerts;

    @override
    int get hashCode =>
        clientId.hashCode +
        questionnaire.hashCode +
        hasAlerts.hashCode;

  factory ClinicalSummaryResponse.fromJson(Map<String, dynamic> json) => _$ClinicalSummaryResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ClinicalSummaryResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

