//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Tipo de recurso que se bloquea
enum ResourceType {
  @JsonValue(r'ROOM')
  ROOM(r'ROOM'),
  @JsonValue(r'EQUIPMENT')
  EQUIPMENT(r'EQUIPMENT');

  const ResourceType(this.value);

  final String value;

  @override
  String toString() => value;
}
