//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// FULL, relleno el cuestionario de salud entero. NO_CHANGE, confirmo que nada habia cambiado desde el vigente. TREATMENT, las preguntas propias de un tratamiento. 
enum QuestionnaireAnswersKind {
  @JsonValue(r'FULL')
  FULL(r'FULL'),
  @JsonValue(r'NO_CHANGE')
  NO_CHANGE(r'NO_CHANGE'),
  @JsonValue(r'TREATMENT')
  TREATMENT(r'TREATMENT');

  const QuestionnaireAnswersKind(this.value);

  final String value;

  @override
  String toString() => value;
}
