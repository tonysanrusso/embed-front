//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Estado de cada servicio de la cita
enum AppointmentLineStatus {
  @JsonValue(r'PENDING')
  PENDING(r'PENDING'),
  @JsonValue(r'IN_PROGRESS')
  IN_PROGRESS(r'IN_PROGRESS'),
  @JsonValue(r'COMPLETED')
  COMPLETED(r'COMPLETED'),
  @JsonValue(r'NOT_PERFORMED')
  NOT_PERFORMED(r'NOT_PERFORMED');

  const AppointmentLineStatus(this.value);

  final String value;

  @override
  String toString() => value;
}
