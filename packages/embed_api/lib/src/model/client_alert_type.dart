//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// ALLERGY y CONTRAINDICATION se anotan a mano. QUESTIONNAIRE sale de una respuesta del cuestionario.
enum ClientAlertType {
  @JsonValue(r'ALLERGY')
  ALLERGY(r'ALLERGY'),
  @JsonValue(r'CONTRAINDICATION')
  CONTRAINDICATION(r'CONTRAINDICATION'),
  @JsonValue(r'QUESTIONNAIRE')
  QUESTIONNAIRE(r'QUESTIONNAIRE');

  const ClientAlertType(this.value);

  final String value;

  @override
  String toString() => value;
}
