//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Una categoria es de servicios o de productos
enum CategoryKind {
  @JsonValue(r'SERVICE')
  SERVICE(r'SERVICE'),
  @JsonValue(r'PRODUCT')
  PRODUCT(r'PRODUCT');

  const CategoryKind(this.value);

  final String value;

  @override
  String toString() => value;
}
