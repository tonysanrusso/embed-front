//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// COLLECTED: cobrado, a la espera de la cita. APPLIED: descontado de su venta. REFUNDED: devuelto en dinero. RETAINED: retenido como penalidad. CREDITED: convertido en saldo a favor. 
enum DepositStatus {
  @JsonValue(r'COLLECTED')
  COLLECTED(r'COLLECTED'),
  @JsonValue(r'APPLIED')
  APPLIED(r'APPLIED'),
  @JsonValue(r'REFUNDED')
  REFUNDED(r'REFUNDED'),
  @JsonValue(r'RETAINED')
  RETAINED(r'RETAINED'),
  @JsonValue(r'CREDITED')
  CREDITED(r'CREDITED');

  const DepositStatus(this.value);

  final String value;

  @override
  String toString() => value;
}
