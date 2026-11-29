//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// OPEN: en preparacion, aun no cobrada. COMPLETED: cobrada. VOIDED: descartada antes de cobrarse, o anulada despues por un administrador. 
enum SaleStatus {
  @JsonValue(r'OPEN')
  OPEN(r'OPEN'),
  @JsonValue(r'COMPLETED')
  COMPLETED(r'COMPLETED'),
  @JsonValue(r'VOIDED')
  VOIDED(r'VOIDED');

  const SaleStatus(this.value);

  final String value;

  @override
  String toString() => value;
}
