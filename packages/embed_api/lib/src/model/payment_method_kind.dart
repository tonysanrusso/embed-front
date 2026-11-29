//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// CASH es el unico que entra y sale del cajon - con el se calcula el vuelto y el arqueo.
enum PaymentMethodKind {
  @JsonValue(r'CASH')
  CASH(r'CASH'),
  @JsonValue(r'CARD')
  CARD(r'CARD'),
  @JsonValue(r'WALLET')
  WALLET(r'WALLET'),
  @JsonValue(r'TRANSFER')
  TRANSFER(r'TRANSFER');

  const PaymentMethodKind(this.value);

  final String value;

  @override
  String toString() => value;
}
