//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'appointment_not_performed_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AppointmentNotPerformedRequest {
  /// Returns a new [AppointmentNotPerformedRequest] instance.
  AppointmentNotPerformedRequest({

    required  this.reason,
  });

  @JsonKey(
    
    name: r'reason',
    required: true,
    includeIfNull: false,
  )


  final String reason;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AppointmentNotPerformedRequest &&
      other.reason == reason;

    @override
    int get hashCode =>
        reason.hashCode;

  factory AppointmentNotPerformedRequest.fromJson(Map<String, dynamic> json) => _$AppointmentNotPerformedRequestFromJson(json);

  Map<String, dynamic> toJson() => _$AppointmentNotPerformedRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

