//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Adelanto que se pide al reservar. FIXED es un importe; PERCENT, un porcentaje del precio.
enum DepositType {
  @JsonValue(r'NONE')
  NONE(r'NONE'),
  @JsonValue(r'FIXED')
  FIXED(r'FIXED'),
  @JsonValue(r'PERCENT')
  PERCENT(r'PERCENT');

  const DepositType(this.value);

  final String value;

  @override
  String toString() => value;
}
