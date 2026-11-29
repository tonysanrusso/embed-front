//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/questionnaire_form.dart';
import 'package:embed_api/src/model/consent_form.dart';
import 'package:json_annotation/json_annotation.dart';

part 'client_mode_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ClientModeResponse {
  /// Returns a new [ClientModeResponse] instance.
  ClientModeResponse({

    required  this.appointmentId,

    required  this.clientName,

    required  this.minor,

     this.questionnaire,

    required  this.consents,
  });

  @JsonKey(
    
    name: r'appointmentId',
    required: true,
    includeIfNull: false,
  )


  final String appointmentId;



  @JsonKey(
    
    name: r'clientName',
    required: true,
    includeIfNull: false,
  )


  final String clientName;



      /// Es menor de edad - firma tambien su madre, padre o tutor
  @JsonKey(
    
    name: r'minor',
    required: true,
    includeIfNull: false,
  )


  final bool minor;



      /// Falta si la cita no tiene el cuestionario pendiente
  @JsonKey(
    
    name: r'questionnaire',
    required: false,
    includeIfNull: false,
  )


  final QuestionnaireForm? questionnaire;



  @JsonKey(
    
    name: r'consents',
    required: true,
    includeIfNull: false,
  )


  final List<ConsentForm> consents;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ClientModeResponse &&
      other.appointmentId == appointmentId &&
      other.clientName == clientName &&
      other.minor == minor &&
      other.questionnaire == questionnaire &&
      other.consents == consents;

    @override
    int get hashCode =>
        appointmentId.hashCode +
        clientName.hashCode +
        minor.hashCode +
        questionnaire.hashCode +
        consents.hashCode;

  factory ClientModeResponse.fromJson(Map<String, dynamic> json) => _$ClientModeResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ClientModeResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

