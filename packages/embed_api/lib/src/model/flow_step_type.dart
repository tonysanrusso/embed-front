//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Los cuatro primeros son de la visita; el resto, de cada servicio.  REGISTRATION_DATA: faltan datos para el registro que exigen los servicios. PRIVACY_POLICY: la clienta acepta la politica de privacidad. PHOTO_AUTHORIZATION: acepta o rechaza las fotos de sus sesiones. HEALTH_QUESTIONNAIRE: rellena el cuestionario de salud o confirma que nada ha cambiado. CONSENT: firma el consentimiento de un servicio; es el unico paso que no se puede omitir. PHOTOS_BEFORE y PHOTOS_AFTER: fotos de la sesion. SESSION_NOTES: notas de la profesional al finalizar. 
enum FlowStepType {
  @JsonValue(r'REGISTRATION_DATA')
  REGISTRATION_DATA(r'REGISTRATION_DATA'),
  @JsonValue(r'PRIVACY_POLICY')
  PRIVACY_POLICY(r'PRIVACY_POLICY'),
  @JsonValue(r'PHOTO_AUTHORIZATION')
  PHOTO_AUTHORIZATION(r'PHOTO_AUTHORIZATION'),
  @JsonValue(r'HEALTH_QUESTIONNAIRE')
  HEALTH_QUESTIONNAIRE(r'HEALTH_QUESTIONNAIRE'),
  @JsonValue(r'CONSENT')
  CONSENT(r'CONSENT'),
  @JsonValue(r'PHOTOS_BEFORE')
  PHOTOS_BEFORE(r'PHOTOS_BEFORE'),
  @JsonValue(r'SESSION_NOTES')
  SESSION_NOTES(r'SESSION_NOTES'),
  @JsonValue(r'PHOTOS_AFTER')
  PHOTOS_AFTER(r'PHOTOS_AFTER');

  const FlowStepType(this.value);

  final String value;

  @override
  String toString() => value;
}
