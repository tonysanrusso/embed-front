//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Por que la cita ya no cabe. CENTER_CLOSED: el centro no abre a esa hora. OUT_OF_SHIFT: su profesional no esta en turno. BLOCKED: la profesional, la cabina o un equipo tienen un bloqueo a esa hora. 
enum AffectedReason {
  @JsonValue(r'CENTER_CLOSED')
  CENTER_CLOSED(r'CENTER_CLOSED'),
  @JsonValue(r'OUT_OF_SHIFT')
  OUT_OF_SHIFT(r'OUT_OF_SHIFT'),
  @JsonValue(r'BLOCKED')
  BLOCKED(r'BLOCKED');

  const AffectedReason(this.value);

  final String value;

  @override
  String toString() => value;
}
