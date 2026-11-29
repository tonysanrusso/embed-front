//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/client_alert_type.dart';
import 'package:json_annotation/json_annotation.dart';

part 'client_alert_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ClientAlertResponse {
  /// Returns a new [ClientAlertResponse] instance.
  ClientAlertResponse({

    required  this.id,

    required  this.clientId,

    required  this.type,

    required  this.description,

     this.questionId,

    required  this.active,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'clientId',
    required: true,
    includeIfNull: false,
  )


  final String clientId;



  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final ClientAlertType type;



  @JsonKey(
    
    name: r'description',
    required: true,
    includeIfNull: false,
  )


  final String description;



      /// Pregunta del cuestionario que la origino
  @JsonKey(
    
    name: r'questionId',
    required: false,
    includeIfNull: false,
  )


  final String? questionId;



  @JsonKey(
    
    name: r'active',
    required: true,
    includeIfNull: false,
  )


  final bool active;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ClientAlertResponse &&
      other.id == id &&
      other.clientId == clientId &&
      other.type == type &&
      other.description == description &&
      other.questionId == questionId &&
      other.active == active;

    @override
    int get hashCode =>
        id.hashCode +
        clientId.hashCode +
        type.hashCode +
        description.hashCode +
        questionId.hashCode +
        active.hashCode;

  factory ClientAlertResponse.fromJson(Map<String, dynamic> json) => _$ClientAlertResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ClientAlertResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

