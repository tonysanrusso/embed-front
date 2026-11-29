//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// WAITING, espera un hueco. BOOKED, se le reservo una cita. CANCELLED, ya no espera.
enum WaitlistStatus {
  @JsonValue(r'WAITING')
  WAITING(r'WAITING'),
  @JsonValue(r'BOOKED')
  BOOKED(r'BOOKED'),
  @JsonValue(r'CANCELLED')
  CANCELLED(r'CANCELLED');

  const WaitlistStatus(this.value);

  final String value;

  @override
  String toString() => value;
}
