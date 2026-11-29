//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'waitlist_booking_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class WaitlistBookingRequest {
  /// Returns a new [WaitlistBookingRequest] instance.
  WaitlistBookingRequest({

    required  this.appointmentId,
  });

  @JsonKey(
    
    name: r'appointmentId',
    required: true,
    includeIfNull: false,
  )


  final String appointmentId;





    @override
    bool operator ==(Object other) => identical(this, other) || other is WaitlistBookingRequest &&
      other.appointmentId == appointmentId;

    @override
    int get hashCode =>
        appointmentId.hashCode;

  factory WaitlistBookingRequest.fromJson(Map<String, dynamic> json) => _$WaitlistBookingRequestFromJson(json);

  Map<String, dynamic> toJson() => _$WaitlistBookingRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

