//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Que mide una cifra o una columna, para presentarla. MONEY: importe en la moneda del informe. COUNT: cantidad. PERCENT: porcentaje, de 0 a 100. HOURS: horas. TEXT: texto. 
enum ReportUnit {
  @JsonValue(r'MONEY')
  MONEY(r'MONEY'),
  @JsonValue(r'COUNT')
  COUNT(r'COUNT'),
  @JsonValue(r'PERCENT')
  PERCENT(r'PERCENT'),
  @JsonValue(r'HOURS')
  HOURS(r'HOURS'),
  @JsonValue(r'TEXT')
  TEXT(r'TEXT');

  const ReportUnit(this.value);

  final String value;

  @override
  String toString() => value;
}
