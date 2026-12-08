//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Estado de la visita. Es independiente del de cada servicio y del de pago. COMPLETED: se hizo al menos uno de sus servicios. NOT_PERFORMED: la clienta vino, pero no se hizo ninguno; no cuenta como visita atendida ni como falta, y un adelanto cobrado queda por decidir (`listUndecidedDeposits`). CANCELLED_ON_TIME: cancelada sin falta, porque la clienta aviso con tiempo o porque la cancelo el centro (`cancellationCause`). CANCELLED_LATE: la clienta aviso tarde, y le cuenta como falta. 
enum VisitStatus {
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

  const VisitStatus(this.value);

  final String value;

  @override
  String toString() => value;
}
