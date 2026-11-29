//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/session_note_value.dart';
import 'package:json_annotation/json_annotation.dart';

part 'session_note_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SessionNoteResponse {
  /// Returns a new [SessionNoteResponse] instance.
  SessionNoteResponse({

    required  this.id,

    required  this.clientId,

    required  this.lineId,

     this.serviceName,

    required  this.complete,

     this.templateId,

    required  this.values,

     this.freeText,

     this.completedBy,

     this.completedAt,

     this.updatedAt,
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
    
    name: r'lineId',
    required: true,
    includeIfNull: false,
  )


  final String lineId;



      /// De que servicio es, con su variante si la llevaba. Viene en la ficha clinica, donde las notas se leen una tras otra; no al escribir la nota de un servicio. 
  @JsonKey(
    
    name: r'serviceName',
    required: false,
    includeIfNull: false,
  )


  final String? serviceName;



  @JsonKey(
    
    name: r'complete',
    required: true,
    includeIfNull: false,
  )


  final bool complete;



  @JsonKey(
    
    name: r'templateId',
    required: false,
    includeIfNull: false,
  )


  final String? templateId;



  @JsonKey(
    
    name: r'values',
    required: true,
    includeIfNull: false,
  )


  final List<SessionNoteValue> values;



  @JsonKey(
    
    name: r'freeText',
    required: false,
    includeIfNull: false,
  )


  final String? freeText;



  @JsonKey(
    
    name: r'completedBy',
    required: false,
    includeIfNull: false,
  )


  final String? completedBy;



  @JsonKey(
    
    name: r'completedAt',
    required: false,
    includeIfNull: false,
  )


  final DateTime? completedAt;



  @JsonKey(
    
    name: r'updatedAt',
    required: false,
    includeIfNull: false,
  )


  final DateTime? updatedAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SessionNoteResponse &&
      other.id == id &&
      other.clientId == clientId &&
      other.lineId == lineId &&
      other.serviceName == serviceName &&
      other.complete == complete &&
      other.templateId == templateId &&
      other.values == values &&
      other.freeText == freeText &&
      other.completedBy == completedBy &&
      other.completedAt == completedAt &&
      other.updatedAt == updatedAt;

    @override
    int get hashCode =>
        id.hashCode +
        clientId.hashCode +
        lineId.hashCode +
        serviceName.hashCode +
        complete.hashCode +
        templateId.hashCode +
        values.hashCode +
        freeText.hashCode +
        completedBy.hashCode +
        completedAt.hashCode +
        updatedAt.hashCode;

  factory SessionNoteResponse.fromJson(Map<String, dynamic> json) => _$SessionNoteResponseFromJson(json);

  Map<String, dynamic> toJson() => _$SessionNoteResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

