//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Modo de facturacion. EXTERNAL: el centro emite el comprobante fuera y anota el numero. MANAGED: lo emite la plataforma. OWN_PROVIDER: lo emite el proveedor del centro. 
enum BillingMode {
  @JsonValue(r'EXTERNAL')
  EXTERNAL(r'EXTERNAL'),
  @JsonValue(r'MANAGED')
  MANAGED(r'MANAGED'),
  @JsonValue(r'OWN_PROVIDER')
  OWN_PROVIDER(r'OWN_PROVIDER');

  const BillingMode(this.value);

  final String value;

  @override
  String toString() => value;
}
