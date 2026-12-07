//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// PENDING_NUMBER: en modo externo, el unico disponible - el centro lo emite fuera de la app y aqui no llega a tener serie ni numero. QUEUED, ACCEPTED y REJECTED son de la facturacion que emita la propia app, aun no disponible. 
enum FiscalDocumentStatus {
  @JsonValue(r'PENDING_NUMBER')
  PENDING_NUMBER(r'PENDING_NUMBER'),
  @JsonValue(r'QUEUED')
  QUEUED(r'QUEUED'),
  @JsonValue(r'ACCEPTED')
  ACCEPTED(r'ACCEPTED'),
  @JsonValue(r'REJECTED')
  REJECTED(r'REJECTED');

  const FiscalDocumentStatus(this.value);

  final String value;

  @override
  String toString() => value;
}
