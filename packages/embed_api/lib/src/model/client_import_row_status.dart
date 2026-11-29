//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// VALID: se importa. DUPLICATE: valida, pero coincide por telefono o documento con una clienta que ya existe o con una fila anterior; solo se importa si se pide. INVALID: no se importa; `problems` dice por que. 
enum ClientImportRowStatus {
  @JsonValue(r'VALID')
  VALID(r'VALID'),
  @JsonValue(r'DUPLICATE')
  DUPLICATE(r'DUPLICATE'),
  @JsonValue(r'INVALID')
  INVALID(r'INVALID');

  const ClientImportRowStatus(this.value);

  final String value;

  @override
  String toString() => value;
}
