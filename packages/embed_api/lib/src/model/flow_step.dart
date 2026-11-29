//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/flow_step_status.dart';
import 'package:embed_api/src/model/flow_step_type.dart';
import 'package:embed_api/src/model/flow_step_actor.dart';
import 'package:json_annotation/json_annotation.dart';

part 'flow_step.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class FlowStep {
  /// Returns a new [FlowStep] instance.
  FlowStep({

    required  this.id,

     this.lineId,

    required  this.type,

    required  this.actor,

    required  this.status,

     this.skipReasonId,

     this.skipReasonText,

     this.resolvedBy,

     this.resolvedAt,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



      /// Servicio de la cita al que pertenece. Falta si el paso es de la visita.
  @JsonKey(
    
    name: r'lineId',
    required: false,
    includeIfNull: false,
  )


  final String? lineId;



  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final FlowStepType type;



  @JsonKey(
    
    name: r'actor',
    required: true,
    includeIfNull: false,
  )


  final FlowStepActor actor;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  )


  final FlowStepStatus status;



      /// Motivo de la lista del centro, si se omitio con uno
  @JsonKey(
    
    name: r'skipReasonId',
    required: false,
    includeIfNull: false,
  )


  final String? skipReasonId;



      /// Motivo escrito, si se omitio sin elegir uno de la lista
  @JsonKey(
    
    name: r'skipReasonText',
    required: false,
    includeIfNull: false,
  )


  final String? skipReasonText;



      /// Empleado que lo hizo u omitio
  @JsonKey(
    
    name: r'resolvedBy',
    required: false,
    includeIfNull: false,
  )


  final String? resolvedBy;



  @JsonKey(
    
    name: r'resolvedAt',
    required: false,
    includeIfNull: false,
  )


  final DateTime? resolvedAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is FlowStep &&
      other.id == id &&
      other.lineId == lineId &&
      other.type == type &&
      other.actor == actor &&
      other.status == status &&
      other.skipReasonId == skipReasonId &&
      other.skipReasonText == skipReasonText &&
      other.resolvedBy == resolvedBy &&
      other.resolvedAt == resolvedAt;

    @override
    int get hashCode =>
        id.hashCode +
        lineId.hashCode +
        type.hashCode +
        actor.hashCode +
        status.hashCode +
        skipReasonId.hashCode +
        skipReasonText.hashCode +
        resolvedBy.hashCode +
        resolvedAt.hashCode;

  factory FlowStep.fromJson(Map<String, dynamic> json) => _$FlowStepFromJson(json);

  Map<String, dynamic> toJson() => _$FlowStepToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

