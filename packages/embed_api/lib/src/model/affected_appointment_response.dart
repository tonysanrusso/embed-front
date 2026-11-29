//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/appointment_response.dart';
import 'package:embed_api/src/model/affected_reason.dart';
import 'package:json_annotation/json_annotation.dart';

part 'affected_appointment_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AffectedAppointmentResponse {
  /// Returns a new [AffectedAppointmentResponse] instance.
  AffectedAppointmentResponse({

    required  this.appointment,

    required  this.reason,

    required  this.message,
  });

  @JsonKey(
    
    name: r'appointment',
    required: true,
    includeIfNull: false,
  )


  final AppointmentResponse appointment;



  @JsonKey(
    
    name: r'reason',
    required: true,
    includeIfNull: false,
  )


  final AffectedReason reason;



      /// El motivo, para mostrarlo
  @JsonKey(
    
    name: r'message',
    required: true,
    includeIfNull: false,
  )


  final String message;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AffectedAppointmentResponse &&
      other.appointment == appointment &&
      other.reason == reason &&
      other.message == message;

    @override
    int get hashCode =>
        appointment.hashCode +
        reason.hashCode +
        message.hashCode;

  factory AffectedAppointmentResponse.fromJson(Map<String, dynamic> json) => _$AffectedAppointmentResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AffectedAppointmentResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

