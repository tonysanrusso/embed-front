//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'incident_justification_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class IncidentJustificationRequest {
  /// Returns a new [IncidentJustificationRequest] instance.
  IncidentJustificationRequest({

    required  this.reason,
  });

  @JsonKey(
    
    name: r'reason',
    required: true,
    includeIfNull: false,
  )


  final String reason;





    @override
    bool operator ==(Object other) => identical(this, other) || other is IncidentJustificationRequest &&
      other.reason == reason;

    @override
    int get hashCode =>
        reason.hashCode;

  factory IncidentJustificationRequest.fromJson(Map<String, dynamic> json) => _$IncidentJustificationRequestFromJson(json);

  Map<String, dynamic> toJson() => _$IncidentJustificationRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

