//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Rol en el panel. SUPERADMIN: todo. SUPPORT: todo salvo cambiar el estado o los modulos de un centro. 
enum PlatformUserRole {
  @JsonValue(r'SUPERADMIN')
  SUPERADMIN(r'SUPERADMIN'),
  @JsonValue(r'SUPPORT')
  SUPPORT(r'SUPPORT');

  const PlatformUserRole(this.value);

  final String value;

  @override
  String toString() => value;
}
