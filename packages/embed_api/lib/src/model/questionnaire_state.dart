//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// MISSING, nunca lo ha rellenado. VALID, lo tiene vigente. EXPIRED, ha pasado el plazo del centro.
enum QuestionnaireState {
  @JsonValue(r'MISSING')
  MISSING(r'MISSING'),
  @JsonValue(r'VALID')
  VALID(r'VALID'),
  @JsonValue(r'EXPIRED')
  EXPIRED(r'EXPIRED');

  const QuestionnaireState(this.value);

  final String value;

  @override
  String toString() => value;
}
