//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/clinical_questionnaire.dart';
import 'package:embed_api/src/model/allergy_test_response.dart';
import 'package:embed_api/src/model/session_photo_response.dart';
import 'package:embed_api/src/model/visit_answers_response.dart';
import 'package:embed_api/src/model/client_alert_response.dart';
import 'package:embed_api/src/model/session_note_response.dart';
import 'package:json_annotation/json_annotation.dart';

part 'clinical_record_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ClinicalRecordResponse {
  /// Returns a new [ClinicalRecordResponse] instance.
  ClinicalRecordResponse({

    required  this.clientId,

    required  this.alerts,

    required  this.questionnaire,

    required  this.visitAnswers,

    required  this.allergyTests,

    required  this.notes,

    required  this.photos,
  });

  @JsonKey(
    
    name: r'clientId',
    required: true,
    includeIfNull: false,
  )


  final String clientId;



      /// Las alertas activas, siempre en cabecera
  @JsonKey(
    
    name: r'alerts',
    required: true,
    includeIfNull: false,
  )


  final List<ClientAlertResponse> alerts;



  @JsonKey(
    
    name: r'questionnaire',
    required: true,
    includeIfNull: false,
  )


  final ClinicalQuestionnaire questionnaire;



      /// Lo que respondio en cada cita, de lo mas reciente a lo mas antiguo, para verlo en el detalle de esa cita 
  @JsonKey(
    
    name: r'visitAnswers',
    required: true,
    includeIfNull: false,
  )


  final List<VisitAnswersResponse> visitAnswers;



  @JsonKey(
    
    name: r'allergyTests',
    required: true,
    includeIfNull: false,
  )


  final List<AllergyTestResponse> allergyTests;



  @JsonKey(
    
    name: r'notes',
    required: true,
    includeIfNull: false,
  )


  final List<SessionNoteResponse> notes;



  @JsonKey(
    
    name: r'photos',
    required: true,
    includeIfNull: false,
  )


  final List<SessionPhotoResponse> photos;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ClinicalRecordResponse &&
      other.clientId == clientId &&
      other.alerts == alerts &&
      other.questionnaire == questionnaire &&
      other.visitAnswers == visitAnswers &&
      other.allergyTests == allergyTests &&
      other.notes == notes &&
      other.photos == photos;

    @override
    int get hashCode =>
        clientId.hashCode +
        alerts.hashCode +
        questionnaire.hashCode +
        visitAnswers.hashCode +
        allergyTests.hashCode +
        notes.hashCode +
        photos.hashCode;

  factory ClinicalRecordResponse.fromJson(Map<String, dynamic> json) => _$ClinicalRecordResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ClinicalRecordResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

