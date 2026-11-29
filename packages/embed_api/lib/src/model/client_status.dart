//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// ACTIVE, en uso. MERGED, fusionada en otra ficha. ANONYMIZED, datos personales suprimidos.
enum ClientStatus {
  @JsonValue(r'ACTIVE')
  ACTIVE(r'ACTIVE'),
  @JsonValue(r'MERGED')
  MERGED(r'MERGED'),
  @JsonValue(r'ANONYMIZED')
  ANONYMIZED(r'ANONYMIZED');

  const ClientStatus(this.value);

  final String value;

  @override
  String toString() => value;
}
