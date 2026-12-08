//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// De quien parte una cancelacion. CLIENT: la clienta avisa de que no viene. CENTER: es cosa del centro (la cita se registro por error, esta repetida o no puede atenderla); nunca es tardia ni cuenta como falta. 
enum AppointmentCancellationCause {
  @JsonValue(r'CLIENT')
  CLIENT(r'CLIENT'),
  @JsonValue(r'CENTER')
  CENTER(r'CENTER');

  const AppointmentCancellationCause(this.value);

  final String value;

  @override
  String toString() => value;
}
