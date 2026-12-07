//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/appointment_response.dart';
import 'package:json_annotation/json_annotation.dart';

part 'handover_left_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class HandoverLeftResponse {
  /// Returns a new [HandoverLeftResponse] instance.
  HandoverLeftResponse({

    required  this.appointment,

    required  this.message,
  });

  @JsonKey(
    
    name: r'appointment',
    required: true,
    includeIfNull: false,
  )


  final AppointmentResponse appointment;



      /// Por que no se ha podido pasar, para mostrarlo
  @JsonKey(
    
    name: r'message',
    required: true,
    includeIfNull: false,
  )


  final String message;





    @override
    bool operator ==(Object other) => identical(this, other) || other is HandoverLeftResponse &&
      other.appointment == appointment &&
      other.message == message;

    @override
    int get hashCode =>
        appointment.hashCode +
        message.hashCode;

  factory HandoverLeftResponse.fromJson(Map<String, dynamic> json) => _$HandoverLeftResponseFromJson(json);

  Map<String, dynamic> toJson() => _$HandoverLeftResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

