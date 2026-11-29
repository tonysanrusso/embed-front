//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// VACATION, LEAVE y DAY_OFF: no trabaja esos dias. SHIFT_CHANGE: hace otro turno en lugar del de su patron. EXTRA_HOURS: hueco extra que se suma a su horario. 
enum ScheduleExceptionType {
  @JsonValue(r'VACATION')
  VACATION(r'VACATION'),
  @JsonValue(r'LEAVE')
  LEAVE(r'LEAVE'),
  @JsonValue(r'DAY_OFF')
  DAY_OFF(r'DAY_OFF'),
  @JsonValue(r'SHIFT_CHANGE')
  SHIFT_CHANGE(r'SHIFT_CHANGE'),
  @JsonValue(r'EXTRA_HOURS')
  EXTRA_HOURS(r'EXTRA_HOURS');

  const ScheduleExceptionType(this.value);

  final String value;

  @override
  String toString() => value;
}
