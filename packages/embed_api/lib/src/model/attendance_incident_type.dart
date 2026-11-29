//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// NO_SHOW, no se presento. LATE_CANCELLATION, cancelo o reprogramo con poca antelacion.
enum AttendanceIncidentType {
  @JsonValue(r'NO_SHOW')
  NO_SHOW(r'NO_SHOW'),
  @JsonValue(r'LATE_CANCELLATION')
  LATE_CANCELLATION(r'LATE_CANCELLATION');

  const AttendanceIncidentType(this.value);

  final String value;

  @override
  String toString() => value;
}
