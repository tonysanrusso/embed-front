//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'flow_line.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class FlowLine {
  /// Returns a new [FlowLine] instance.
  FlowLine({

    required  this.lineId,

    required  this.consentSigned,

    required  this.questionnaireMissing,

    required  this.readyToStart,
  });

  @JsonKey(
    
    name: r'lineId',
    required: true,
    includeIfNull: false,
  )


  final String lineId;



      /// El servicio no requiere consentimiento, o lo tiene firmado en esta cita. Sin el no se puede iniciar. 
  @JsonKey(
    
    name: r'consentSigned',
    required: true,
    includeIfNull: false,
  )


  final bool consentSigned;



      /// El servicio pide el cuestionario de salud y sigue pendiente: mientras tanto no se puede iniciar (`ERR-APT-4237`). Se resuelve cuando la clienta lo responde o cuando alguien lo omite con su motivo. Los servicios de la cita que no lo piden no esperan. 
  @JsonKey(
    
    name: r'questionnaireMissing',
    required: true,
    includeIfNull: false,
  )


  final bool questionnaireMissing;



      /// Lista para pasar - la clienta ya ha hecho todo lo que le toca antes de este servicio
  @JsonKey(
    
    name: r'readyToStart',
    required: true,
    includeIfNull: false,
  )


  final bool readyToStart;





    @override
    bool operator ==(Object other) => identical(this, other) || other is FlowLine &&
      other.lineId == lineId &&
      other.consentSigned == consentSigned &&
      other.questionnaireMissing == questionnaireMissing &&
      other.readyToStart == readyToStart;

    @override
    int get hashCode =>
        lineId.hashCode +
        consentSigned.hashCode +
        questionnaireMissing.hashCode +
        readyToStart.hashCode;

  factory FlowLine.fromJson(Map<String, dynamic> json) => _$FlowLineFromJson(json);

  Map<String, dynamic> toJson() => _$FlowLineToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

