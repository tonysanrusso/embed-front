import 'dart:typed_data';

import '../model/accepted_method.dart';
import '../model/cash_rules.dart';
import '../model/ticket_printer_setup.dart';

/// Lo que el centro configura de su caja. Las operaciones lanzan `SettingsFailure`.
abstract interface class CashSettingsGateway {
  Future<CashRules> rules();

  /// Guarda las reglas y devuelve cómo han quedado.
  Future<CashRules> saveRules(CashRules rules);

  /// Los métodos de pago del país, en el orden en que la caja los ofrece.
  Future<List<AcceptedMethod>> methods();

  /// Acepta un método de pago, o deja de aceptarlo. El centro se queda al menos con uno.
  Future<void> setMethod(String methodId, {required bool enabled});

  /// Dice lo que al centro le cuesta cobrar con un método. Vale para lo que se cobre desde
  /// ahora; el efectivo no tiene comisión.
  Future<void> setMethodFee(String methodId, MethodFee fee);

  /// Pone los métodos de pago, todos de una vez, en el orden en que la caja los ofrece.
  Future<void> orderMethods(List<String> methodIds);

  /// La impresora de tickets del centro; `null` si no tiene.
  Future<TicketPrinterSetup?> ticketPrinter();

  /// Pone o cambia la impresora de tickets; con `null`, el centro se queda sin ella.
  Future<void> saveTicketPrinter(TicketPrinterSetup? printer);

  /// Un ticket de prueba, en PDF, en una tira del ancho de ese rollo.
  Future<Uint8List> sampleTicket(PrinterRoll roll);
}
