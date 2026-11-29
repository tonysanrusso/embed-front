//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/appointment_response.dart';
import 'package:embed_api/src/model/flow_line.dart';
import 'package:embed_api/src/model/flow_step.dart';
import 'package:json_annotation/json_annotation.dart';

part 'appointment_flow_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AppointmentFlowResponse {
  /// Returns a new [AppointmentFlowResponse] instance.
  AppointmentFlowResponse({

    required  this.appointment,

    required  this.steps,

     this.nextStepId,

    required  this.lines,
  });

  @JsonKey(
    
    name: r'appointment',
    required: true,
    includeIfNull: false,
  )


  final AppointmentResponse appointment;



      /// Primero los de la visita y despues los de cada servicio, en el orden en que se recorren
  @JsonKey(
    
    name: r'steps',
    required: true,
    includeIfNull: false,
  )


  final List<FlowStep> steps;



      /// El siguiente paso - el primero que sigue pendiente. Falta si no queda ninguno.
  @JsonKey(
    
    name: r'nextStepId',
    required: false,
    includeIfNull: false,
  )


  final String? nextStepId;



  @JsonKey(
    
    name: r'lines',
    required: true,
    includeIfNull: false,
  )


  final List<FlowLine> lines;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AppointmentFlowResponse &&
      other.appointment == appointment &&
      other.steps == steps &&
      other.nextStepId == nextStepId &&
      other.lines == lines;

    @override
    int get hashCode =>
        appointment.hashCode +
        steps.hashCode +
        nextStepId.hashCode +
        lines.hashCode;

  factory AppointmentFlowResponse.fromJson(Map<String, dynamic> json) => _$AppointmentFlowResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AppointmentFlowResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

