//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// WORKING: tiene horario ese dia. OFF: no le toca trabajar segun su patron, o no tiene patron. VACATION, LEAVE y DAY_OFF: una excepcion le libra el dia. 
enum WorkDayStatus {
  @JsonValue(r'WORKING')
  WORKING(r'WORKING'),
  @JsonValue(r'OFF')
  OFF(r'OFF'),
  @JsonValue(r'VACATION')
  VACATION(r'VACATION'),
  @JsonValue(r'LEAVE')
  LEAVE(r'LEAVE'),
  @JsonValue(r'DAY_OFF')
  DAY_OFF(r'DAY_OFF');

  const WorkDayStatus(this.value);

  final String value;

  @override
  String toString() => value;
}
