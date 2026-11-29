//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Entradas: DEPOSIT (un adelanto convertido), UNPERFORMED_SERVICE (un servicio cobrado y no realizado), SALE_VOID (lo que una venta anulada devuelve como saldo). Salidas: SALE_USE (uso en una venta), CASH_REFUND (devuelto en dinero), EXPIRY (caducado). 
enum CreditOrigin {
  @JsonValue(r'DEPOSIT')
  DEPOSIT(r'DEPOSIT'),
  @JsonValue(r'UNPERFORMED_SERVICE')
  UNPERFORMED_SERVICE(r'UNPERFORMED_SERVICE'),
  @JsonValue(r'SALE_VOID')
  SALE_VOID(r'SALE_VOID'),
  @JsonValue(r'SALE_USE')
  SALE_USE(r'SALE_USE'),
  @JsonValue(r'CASH_REFUND')
  CASH_REFUND(r'CASH_REFUND'),
  @JsonValue(r'EXPIRY')
  EXPIRY(r'EXPIRY');

  const CreditOrigin(this.value);

  final String value;

  @override
  String toString() => value;
}
