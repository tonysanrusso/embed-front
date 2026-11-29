//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// HEALTH_QUESTIONNAIRE: cuestionario de salud general del centro. TREATMENT_QUESTIONS: preguntas propias de un tratamiento. CONSENT: consentimiento informado. El resto son textos que la clienta acepta o rechaza: autorizacion de fotos clinicas, politica de privacidad, comunicaciones comerciales y uso de sus fotos en publicidad. 
enum TemplateType {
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

  const TemplateType(this.value);

  final String value;

  @override
  String toString() => value;
}
