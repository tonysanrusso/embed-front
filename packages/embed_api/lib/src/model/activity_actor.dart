//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// EMPLOYEE alguien del centro; PLATFORM_USER el equipo de la plataforma; SYSTEM una tarea automatica.
enum ActivityActor {
  @JsonValue(r'EMPLOYEE')
  EMPLOYEE(r'EMPLOYEE'),
  @JsonValue(r'PLATFORM_USER')
  PLATFORM_USER(r'PLATFORM_USER'),
  @JsonValue(r'SYSTEM')
  SYSTEM(r'SYSTEM');

  const ActivityActor(this.value);

  final String value;

  @override
  String toString() => value;
}
