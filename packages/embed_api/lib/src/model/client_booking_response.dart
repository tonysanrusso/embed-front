//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'client_booking_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ClientBookingResponse {
  /// Returns a new [ClientBookingResponse] instance.
  ClientBookingResponse({

    required  this.startsAt,

    required  this.endsAt,

    required  this.professionalIds,
  });

  @JsonKey(
    
    name: r'startsAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime startsAt;



  @JsonKey(
    
    name: r'endsAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime endsAt;



      /// Quien la atiende, sin repetir
  @JsonKey(
    
    name: r'professionalIds',
    required: true,
    includeIfNull: false,
  )


  final List<String> professionalIds;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ClientBookingResponse &&
      other.startsAt == startsAt &&
      other.endsAt == endsAt &&
      other.professionalIds == professionalIds;

    @override
    int get hashCode =>
        startsAt.hashCode +
        endsAt.hashCode +
        professionalIds.hashCode;

  factory ClientBookingResponse.fromJson(Map<String, dynamic> json) => _$ClientBookingResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ClientBookingResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

