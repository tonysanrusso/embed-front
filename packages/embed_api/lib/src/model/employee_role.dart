//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Rol en el centro. PROFESSIONAL se combina con cualquiera y los permisos se suman; ADMIN y RECEPTION no van juntos, porque administrar ya incluye todo lo de recepcion (`ERR-STF-4226`). 
enum EmployeeRole {
  @JsonValue(r'ADMIN')
  ADMIN(r'ADMIN'),
  @JsonValue(r'RECEPTION')
  RECEPTION(r'RECEPTION'),
  @JsonValue(r'PROFESSIONAL')
  PROFESSIONAL(r'PROFESSIONAL');

  const EmployeeRole(this.value);

  final String value;

  @override
  String toString() => value;
}
