//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// BOOKED, reservada con antelacion. WALK_IN, atencion sin cita.
enum AppointmentOrigin {
  @JsonValue(r'BOOKED')
  BOOKED(r'BOOKED'),
  @JsonValue(r'WALK_IN')
  WALK_IN(r'WALK_IN');

  const AppointmentOrigin(this.value);

  final String value;

  @override
  String toString() => value;
}
