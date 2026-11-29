//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// TABLET, firmado con el lapiz. PAPER, firmado en papel y fotografiado con la app.
enum SignatureMethod {
  @JsonValue(r'TABLET')
  TABLET(r'TABLET'),
  @JsonValue(r'PAPER')
  PAPER(r'PAPER');

  const SignatureMethod(this.value);

  final String value;

  @override
  String toString() => value;
}
