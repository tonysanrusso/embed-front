//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// En que esta la cita. PENDING_DEPOSIT, BOOKED y CONFIRMED: reservada. ARRIVED e IN_PROGRESS: esta en el centro. COMPLETED: vino y se la atendio. NOT_PERFORMED: vino, pero no se le hizo nada. CANCELLED_ON_TIME y CANCELLED_LATE: se cancelo. NO_SHOW: no se presento. 
enum ClientVisitStatus {
  @JsonValue(r'PENDING_DEPOSIT')
  PENDING_DEPOSIT(r'PENDING_DEPOSIT'),
  @JsonValue(r'BOOKED')
  BOOKED(r'BOOKED'),
  @JsonValue(r'CONFIRMED')
  CONFIRMED(r'CONFIRMED'),
  @JsonValue(r'ARRIVED')
  ARRIVED(r'ARRIVED'),
  @JsonValue(r'IN_PROGRESS')
  IN_PROGRESS(r'IN_PROGRESS'),
  @JsonValue(r'COMPLETED')
  COMPLETED(r'COMPLETED'),
  @JsonValue(r'NOT_PERFORMED')
  NOT_PERFORMED(r'NOT_PERFORMED'),
  @JsonValue(r'CANCELLED_ON_TIME')
  CANCELLED_ON_TIME(r'CANCELLED_ON_TIME'),
  @JsonValue(r'CANCELLED_LATE')
  CANCELLED_LATE(r'CANCELLED_LATE'),
  @JsonValue(r'NO_SHOW')
  NO_SHOW(r'NO_SHOW');

  const ClientVisitStatus(this.value);

  final String value;

  @override
  String toString() => value;
}
