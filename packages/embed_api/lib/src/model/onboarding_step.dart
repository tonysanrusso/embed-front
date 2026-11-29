//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Los pasos del asistente, en su orden. BUSINESS_DATA: datos del negocio. CENTER_TYPE: tipo de centro. OPENING_HOURS: horario y cierres. RESOURCES: cabinas y equipos. CATALOG: al menos un servicio que alguien del equipo hace. TEAM: empleados y turnos. DOCUMENTS: consentimientos y cuestionarios. CASH: caja. PRIVACY_POLICY: politica de privacidad. 
enum OnboardingStep {
  @JsonValue(r'BUSINESS_DATA')
  BUSINESS_DATA(r'BUSINESS_DATA'),
  @JsonValue(r'CENTER_TYPE')
  CENTER_TYPE(r'CENTER_TYPE'),
  @JsonValue(r'OPENING_HOURS')
  OPENING_HOURS(r'OPENING_HOURS'),
  @JsonValue(r'RESOURCES')
  RESOURCES(r'RESOURCES'),
  @JsonValue(r'CATALOG')
  CATALOG(r'CATALOG'),
  @JsonValue(r'TEAM')
  TEAM(r'TEAM'),
  @JsonValue(r'DOCUMENTS')
  DOCUMENTS(r'DOCUMENTS'),
  @JsonValue(r'CASH')
  CASH(r'CASH'),
  @JsonValue(r'PRIVACY_POLICY')
  PRIVACY_POLICY(r'PRIVACY_POLICY');

  const OnboardingStep(this.value);

  final String value;

  @override
  String toString() => value;
}
