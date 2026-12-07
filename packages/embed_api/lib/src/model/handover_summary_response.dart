//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'handover_summary_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class HandoverSummaryResponse {
  /// Returns a new [HandoverSummaryResponse] instance.
  HandoverSummaryResponse({

    required  this.appointments,
  });

      /// Citas por venir con algun servicio suyo sin empezar
  @JsonKey(
    
    name: r'appointments',
    required: true,
    includeIfNull: false,
  )


  final int appointments;





    @override
    bool operator ==(Object other) => identical(this, other) || other is HandoverSummaryResponse &&
      other.appointments == appointments;

    @override
    int get hashCode =>
        appointments.hashCode;

  factory HandoverSummaryResponse.fromJson(Map<String, dynamic> json) => _$HandoverSummaryResponseFromJson(json);

  Map<String, dynamic> toJson() => _$HandoverSummaryResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

