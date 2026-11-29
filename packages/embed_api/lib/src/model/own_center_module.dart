//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Modulo que el centro tiene encendido
enum OwnCenterModule {
  @JsonValue(r'CLINICAL_RECORD')
  CLINICAL_RECORD(r'CLINICAL_RECORD'),
  @JsonValue(r'CLINICAL_PHOTOS')
  CLINICAL_PHOTOS(r'CLINICAL_PHOTOS'),
  @JsonValue(r'MANAGED_BILLING')
  MANAGED_BILLING(r'MANAGED_BILLING');

  const OwnCenterModule(this.value);

  final String value;

  @override
  String toString() => value;
}
