//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Estado del centro. TRIAL y ACTIVE: todo. SUSPENDED: solo lectura; la app muestra el aviso \"Cuenta suspendida, regulariza tu pago\". Un centro bloqueado no llega a recibir esta respuesta. 
enum OwnCenterStatus {
  @JsonValue(r'TRIAL')
  TRIAL(r'TRIAL'),
  @JsonValue(r'ACTIVE')
  ACTIVE(r'ACTIVE'),
  @JsonValue(r'SUSPENDED')
  SUSPENDED(r'SUSPENDED'),
  @JsonValue(r'BLOCKED')
  BLOCKED(r'BLOCKED');

  const OwnCenterStatus(this.value);

  final String value;

  @override
  String toString() => value;
}
