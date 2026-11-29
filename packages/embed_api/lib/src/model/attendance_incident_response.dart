//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/attendance_incident_type.dart';
import 'package:json_annotation/json_annotation.dart';

part 'attendance_incident_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AttendanceIncidentResponse {
  /// Returns a new [AttendanceIncidentResponse] instance.
  AttendanceIncidentResponse({

    required  this.id,

    required  this.appointmentId,

    required  this.type,

    required  this.occurredAt,

    required  this.justified,

     this.justifiedBy,

     this.justifiedAt,

     this.justificationReason,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'appointmentId',
    required: true,
    includeIfNull: false,
  )


  final String appointmentId;



  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final AttendanceIncidentType type;



  @JsonKey(
    
    name: r'occurredAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime occurredAt;



  @JsonKey(
    
    name: r'justified',
    required: true,
    includeIfNull: false,
  )


  final bool justified;



  @JsonKey(
    
    name: r'justifiedBy',
    required: false,
    includeIfNull: false,
  )


  final String? justifiedBy;



  @JsonKey(
    
    name: r'justifiedAt',
    required: false,
    includeIfNull: false,
  )


  final DateTime? justifiedAt;



  @JsonKey(
    
    name: r'justificationReason',
    required: false,
    includeIfNull: false,
  )


  final String? justificationReason;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AttendanceIncidentResponse &&
      other.id == id &&
      other.appointmentId == appointmentId &&
      other.type == type &&
      other.occurredAt == occurredAt &&
      other.justified == justified &&
      other.justifiedBy == justifiedBy &&
      other.justifiedAt == justifiedAt &&
      other.justificationReason == justificationReason;

    @override
    int get hashCode =>
        id.hashCode +
        appointmentId.hashCode +
        type.hashCode +
        occurredAt.hashCode +
        justified.hashCode +
        justifiedBy.hashCode +
        justifiedAt.hashCode +
        justificationReason.hashCode;

  factory AttendanceIncidentResponse.fromJson(Map<String, dynamic> json) => _$AttendanceIncidentResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AttendanceIncidentResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

