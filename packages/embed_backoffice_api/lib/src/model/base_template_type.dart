//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// HEALTH_QUESTIONNAIRE y TREATMENT_QUESTIONS son cuestionarios y llevan preguntas. El resto son textos que la clienta lee y acepta o firma. 
enum BaseTemplateType {
  @JsonValue(r'HEALTH_QUESTIONNAIRE')
  HEALTH_QUESTIONNAIRE(r'HEALTH_QUESTIONNAIRE'),
  @JsonValue(r'TREATMENT_QUESTIONS')
  TREATMENT_QUESTIONS(r'TREATMENT_QUESTIONS'),
  @JsonValue(r'CONSENT')
  CONSENT(r'CONSENT'),
  @JsonValue(r'PHOTO_AUTHORIZATION')
  PHOTO_AUTHORIZATION(r'PHOTO_AUTHORIZATION'),
  @JsonValue(r'PRIVACY_POLICY')
  PRIVACY_POLICY(r'PRIVACY_POLICY'),
  @JsonValue(r'MARKETING_CONSENT')
  MARKETING_CONSENT(r'MARKETING_CONSENT'),
  @JsonValue(r'PHOTO_PUBLICITY')
  PHOTO_PUBLICITY(r'PHOTO_PUBLICITY');

  const BaseTemplateType(this.value);

  final String value;

  @override
  String toString() => value;
}
