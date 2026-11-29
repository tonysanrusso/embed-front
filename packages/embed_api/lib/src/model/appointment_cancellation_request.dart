//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'appointment_cancellation_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AppointmentCancellationRequest {
  /// Returns a new [AppointmentCancellationRequest] instance.
  AppointmentCancellationRequest({

     this.reason,
  });

  @JsonKey(
    
    name: r'reason',
    required: false,
    includeIfNull: false,
  )


  final String? reason;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AppointmentCancellationRequest &&
      other.reason == reason;

    @override
    int get hashCode =>
        reason.hashCode;

  factory AppointmentCancellationRequest.fromJson(Map<String, dynamic> json) => _$AppointmentCancellationRequestFromJson(json);

  Map<String, dynamic> toJson() => _$AppointmentCancellationRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

