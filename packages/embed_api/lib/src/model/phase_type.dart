//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// WORK ocupa a la profesional. WAIT la deja libre mientras actua un producto.
enum PhaseType {
  @JsonValue(r'WORK')
  WORK(r'WORK'),
  @JsonValue(r'WAIT')
  WAIT(r'WAIT');

  const PhaseType(this.value);

  final String value;

  @override
  String toString() => value;
}
