//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// TEXT, texto. NUMBER, numero. SELECT, una opcion de una lista. PRODUCT_LOT, un producto con su lote.
enum NoteFieldType {
  @JsonValue(r'TEXT')
  TEXT(r'TEXT'),
  @JsonValue(r'NUMBER')
  NUMBER(r'NUMBER'),
  @JsonValue(r'SELECT')
  SELECT(r'SELECT'),
  @JsonValue(r'PRODUCT_LOT')
  PRODUCT_LOT(r'PRODUCT_LOT');

  const NoteFieldType(this.value);

  final String value;

  @override
  String toString() => value;
}
