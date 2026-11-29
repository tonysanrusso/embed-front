//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Estado comercial del centro. TRIAL y ACTIVE: puede hacer todo. SUSPENDED: solo lectura. BLOCKED: nada, solo la pantalla de contacto con soporte. 
enum CenterStatus {
  @JsonValue(r'TRIAL')
  TRIAL(r'TRIAL'),
  @JsonValue(r'ACTIVE')
  ACTIVE(r'ACTIVE'),
  @JsonValue(r'SUSPENDED')
  SUSPENDED(r'SUSPENDED'),
  @JsonValue(r'BLOCKED')
  BLOCKED(r'BLOCKED');

  const CenterStatus(this.value);

  final String value;

  @override
  String toString() => value;
}
