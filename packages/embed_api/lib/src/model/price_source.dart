//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// De donde sale el precio aplicado
enum PriceSource {
  @JsonValue(r'PROFESSIONAL')
  PROFESSIONAL(r'PROFESSIONAL'),
  @JsonValue(r'LEVEL')
  LEVEL(r'LEVEL'),
  @JsonValue(r'BASE')
  BASE(r'BASE');

  const PriceSource(this.value);

  final String value;

  @override
  String toString() => value;
}
