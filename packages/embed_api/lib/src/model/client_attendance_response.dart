//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:embed_api/src/model/attendance_incident_response.dart';
import 'package:json_annotation/json_annotation.dart';

part 'client_attendance_response.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ClientAttendanceResponse {
  /// Returns a new [ClientAttendanceResponse] instance.
  ClientAttendanceResponse({

    required  this.total,

    required  this.recent,

    required  this.depositRequired,

    required  this.incidents,
  });

      /// Faltas y cancelaciones tardias de toda su historia, justificadas o no. Nunca vuelve a cero.
  @JsonKey(
    
    name: r'total',
    required: true,
    includeIfNull: false,
  )


  final int total;



      /// Las no justificadas del periodo que mira la regla del centro. Cero si el centro no usa la regla.
  @JsonKey(
    
    name: r'recent',
    required: true,
    includeIfNull: false,
  )


  final int recent;



      /// Cumple la regla de faltas y su proxima cita exige adelanto
  @JsonKey(
    
    name: r'depositRequired',
    required: true,
    includeIfNull: false,
  )


  final bool depositRequired;



      /// El historial, de la mas reciente a la mas antigua
  @JsonKey(
    
    name: r'incidents',
    required: true,
    includeIfNull: false,
  )


  final List<AttendanceIncidentResponse> incidents;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ClientAttendanceResponse &&
      other.total == total &&
      other.recent == recent &&
      other.depositRequired == depositRequired &&
      other.incidents == incidents;

    @override
    int get hashCode =>
        total.hashCode +
        recent.hashCode +
        depositRequired.hashCode +
        incidents.hashCode;

  factory ClientAttendanceResponse.fromJson(Map<String, dynamic> json) => _$ClientAttendanceResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ClientAttendanceResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

