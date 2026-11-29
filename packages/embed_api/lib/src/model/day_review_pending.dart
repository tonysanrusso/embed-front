//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// INCOMPLETE_RECORD: algun servicio exige registro completo y a la ficha le faltan el documento o la fecha de nacimiento. UNPAID_DEPOSIT: la cita sigue pendiente de su adelanto. NEW_CLIENT: es su primera visita. UNCONFIRMED: aun no ha confirmado que viene. 
enum DayReviewPending {
  @JsonValue(r'INCOMPLETE_RECORD')
  INCOMPLETE_RECORD(r'INCOMPLETE_RECORD'),
  @JsonValue(r'UNPAID_DEPOSIT')
  UNPAID_DEPOSIT(r'UNPAID_DEPOSIT'),
  @JsonValue(r'NEW_CLIENT')
  NEW_CLIENT(r'NEW_CLIENT'),
  @JsonValue(r'UNCONFIRMED')
  UNCONFIRMED(r'UNCONFIRMED');

  const DayReviewPending(this.value);

  final String value;

  @override
  String toString() => value;
}
