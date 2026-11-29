//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Estado de pago de la cita. No depende del estado de los servicios.
enum AppointmentPaymentStatus {
  @JsonValue(r'UNPAID')
  UNPAID(r'UNPAID'),
  @JsonValue(r'DEPOSIT_PAID')
  DEPOSIT_PAID(r'DEPOSIT_PAID'),
  @JsonValue(r'PAID')
  PAID(r'PAID');

  const AppointmentPaymentStatus(this.value);

  final String value;

  @override
  String toString() => value;
}
