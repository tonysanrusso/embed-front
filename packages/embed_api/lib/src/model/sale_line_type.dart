//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

enum SaleLineType {
  @JsonValue(r'SERVICE')
  SERVICE(r'SERVICE'),
  @JsonValue(r'PRODUCT')
  PRODUCT(r'PRODUCT'),
  @JsonValue(r'DEPOSIT')
  DEPOSIT(r'DEPOSIT');

  const SaleLineType(this.value);

  final String value;

  @override
  String toString() => value;
}
