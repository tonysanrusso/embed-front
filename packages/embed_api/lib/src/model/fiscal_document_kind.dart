//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// RECEIPT, a consumidor final (boleta). INVOICE, a un contribuyente (factura). CREDIT_NOTE, anula otro.
enum FiscalDocumentKind {
  @JsonValue(r'RECEIPT')
  RECEIPT(r'RECEIPT'),
  @JsonValue(r'INVOICE')
  INVOICE(r'INVOICE'),
  @JsonValue(r'CREDIT_NOTE')
  CREDIT_NOTE(r'CREDIT_NOTE');

  const FiscalDocumentKind(this.value);

  final String value;

  @override
  String toString() => value;
}
