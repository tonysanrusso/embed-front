//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Nivel de registro que la ficha ha alcanzado. BASIC: nombre y telefono. FULL: ademas documento y fecha de nacimiento. Lo calcula el servidor a partir de los datos. 
enum ClientRegistrationLevel {
  @JsonValue(r'BASIC')
  BASIC(r'BASIC'),
  @JsonValue(r'FULL')
  FULL(r'FULL');

  const ClientRegistrationLevel(this.value);

  final String value;

  @override
  String toString() => value;
}
