//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/appointment_cancellation_cause.dart';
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

    required  this.cause,

     this.reason,
  });

  @JsonKey(
    
    name: r'cause',
    required: true,
    includeIfNull: false,
  )


  final AppointmentCancellationCause cause;



      /// Obligatorio si la cancela el centro (`CENTER`)
  @JsonKey(
    
    name: r'reason',
    required: false,
    includeIfNull: false,
  )


  final String? reason;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AppointmentCancellationRequest &&
      other.cause == cause &&
      other.reason == reason;

    @override
    int get hashCode =>
        cause.hashCode +
        reason.hashCode;

  factory AppointmentCancellationRequest.fromJson(Map<String, dynamic> json) => _$AppointmentCancellationRequestFromJson(json);

  Map<String, dynamic> toJson() => _$AppointmentCancellationRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

