//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Registro minimo de la clienta. WALK_IN: ninguno. BASIC: nombre y telefono. FULL: ademas documento, fecha de nacimiento y cuestionario de salud. 
enum RegistrationLevel {
  @JsonValue(r'WALK_IN')
  WALK_IN(r'WALK_IN'),
  @JsonValue(r'BASIC')
  BASIC(r'BASIC'),
  @JsonValue(r'FULL')
  FULL(r'FULL');

  const RegistrationLevel(this.value);

  final String value;

  @override
  String toString() => value;
}
