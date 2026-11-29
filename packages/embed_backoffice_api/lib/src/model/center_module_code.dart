//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Modulo activable. CLINICAL_RECORD: ficha clinica y consentimientos. CLINICAL_PHOTOS: fotos clinicas. MANAGED_BILLING: facturacion gestionada por la plataforma. 
enum CenterModuleCode {
  @JsonValue(r'CLINICAL_RECORD')
  CLINICAL_RECORD(r'CLINICAL_RECORD'),
  @JsonValue(r'CLINICAL_PHOTOS')
  CLINICAL_PHOTOS(r'CLINICAL_PHOTOS'),
  @JsonValue(r'MANAGED_BILLING')
  MANAGED_BILLING(r'MANAGED_BILLING');

  const CenterModuleCode(this.value);

  final String value;

  @override
  String toString() => value;
}
