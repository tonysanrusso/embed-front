//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/appointment_response.dart';
import 'package:embed_api/src/model/skipped_occurrence.dart';
import 'package:json_annotation/json_annotation.dart';

part 'recurring_appointment_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RecurringAppointmentResponse {
  /// Returns a new [RecurringAppointmentResponse] instance.
  RecurringAppointmentResponse({

    required  this.seriesId,

    required  this.booked,

    required  this.skipped,
  });

  @JsonKey(
    
    name: r'seriesId',
    required: true,
    includeIfNull: false,
  )


  final String seriesId;



      /// Las citas reservadas, por fecha
  @JsonKey(
    
    name: r'booked',
    required: true,
    includeIfNull: false,
  )


  final List<AppointmentResponse> booked;



      /// Las que no caben
  @JsonKey(
    
    name: r'skipped',
    required: true,
    includeIfNull: false,
  )


  final List<SkippedOccurrence> skipped;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RecurringAppointmentResponse &&
      other.seriesId == seriesId &&
      other.booked == booked &&
      other.skipped == skipped;

    @override
    int get hashCode =>
        seriesId.hashCode +
        booked.hashCode +
        skipped.hashCode;

  factory RecurringAppointmentResponse.fromJson(Map<String, dynamic> json) => _$RecurringAppointmentResponseFromJson(json);

  Map<String, dynamic> toJson() => _$RecurringAppointmentResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

