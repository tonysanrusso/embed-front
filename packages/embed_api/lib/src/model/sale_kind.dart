//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// APPOINTMENT: la venta de una cita. QUICK_SALE: productos sueltos, sin ocupar agenda. DEPOSIT: el cobro del adelanto de una cita. 
enum SaleKind {
  @JsonValue(r'APPOINTMENT')
  APPOINTMENT(r'APPOINTMENT'),
  @JsonValue(r'QUICK_SALE')
  QUICK_SALE(r'QUICK_SALE'),
  @JsonValue(r'DEPOSIT')
  DEPOSIT(r'DEPOSIT');

  const SaleKind(this.value);

  final String value;

  @override
  String toString() => value;
}
