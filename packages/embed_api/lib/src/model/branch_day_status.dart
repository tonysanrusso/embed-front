//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// `OPEN` abre; `CLOSED` ese dia de la semana no abre; `CLOSURE` lo cubre un cierre puntual; `HOLIDAY` es un feriado en el que la sede no abre. 
enum BranchDayStatus {
  @JsonValue(r'OPEN')
  OPEN(r'OPEN'),
  @JsonValue(r'CLOSED')
  CLOSED(r'CLOSED'),
  @JsonValue(r'CLOSURE')
  CLOSURE(r'CLOSURE'),
  @JsonValue(r'HOLIDAY')
  HOLIDAY(r'HOLIDAY');

  const BranchDayStatus(this.value);

  final String value;

  @override
  String toString() => value;
}
