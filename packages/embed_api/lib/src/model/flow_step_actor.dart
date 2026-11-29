//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Quien hace el paso - recepcion, la clienta en la tablet o la profesional
enum FlowStepActor {
  @JsonValue(r'FRONT_DESK')
  FRONT_DESK(r'FRONT_DESK'),
  @JsonValue(r'CLIENT')
  CLIENT(r'CLIENT'),
  @JsonValue(r'PROFESSIONAL')
  PROFESSIONAL(r'PROFESSIONAL');

  const FlowStepActor(this.value);

  final String value;

  @override
  String toString() => value;
}
