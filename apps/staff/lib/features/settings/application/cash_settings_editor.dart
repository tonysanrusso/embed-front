import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/printing/ticket_printing.dart';
import '../domain/model/accepted_method.dart';
import '../domain/model/cash_rules.dart';
import '../domain/model/ticket_printer_setup.dart';
import 'settings_ports.dart';

// No se descarta al dejar de mirarlo: guardar lleva su tiempo y, al acabar, todavía tiene
// que poner al día lo que se ve.
final cashSettingsEditorProvider = Provider<CashSettingsEditor>(
  CashSettingsEditor.new,
);

/// Cambia lo que el centro configura de su caja y pone al día lo que se estaba viendo.
/// Las operaciones lanzan `SettingsFailure`.
class CashSettingsEditor {
  const CashSettingsEditor(this._ref);

  final Ref _ref;

  /// Guarda las reglas y devuelve cómo han quedado.
  Future<CashRules> saveRules(CashRules rules) async {
    final saved = await _ref.read(cashSettingsGatewayProvider).saveRules(rules);
    _ref.invalidate(cashRulesProvider);
    return saved;
  }

  /// Acepta un método de pago, o deja de aceptarlo, y espera a ver cómo quedan todos.
  Future<void> setMethod(String methodId, {required bool enabled}) async {
    await _ref
        .read(cashSettingsGatewayProvider)
        .setMethod(methodId, enabled: enabled);
    _ref.invalidate(acceptedMethodsProvider);
    await _ref.read(acceptedMethodsProvider.future);
  }

  /// Dice lo que cuesta cobrar con un método de pago, y espera a ver cómo quedan todos.
  Future<void> setMethodFee(String methodId, MethodFee fee) async {
    await _ref.read(cashSettingsGatewayProvider).setMethodFee(methodId, fee);
    _ref.invalidate(acceptedMethodsProvider);
    await _ref.read(acceptedMethodsProvider.future);
  }

  /// Lleva un método un puesto arriba o abajo en el orden en que la caja los ofrece, y
  /// espera a ver cómo quedan todos.
  Future<void> moveMethod(
    List<AcceptedMethod> methods,
    AcceptedMethod method, {
    required bool up,
  }) async {
    final ids = [for (final one in methods) one.id];
    final from = ids.indexOf(method.id);
    final to = up ? from - 1 : from + 1;
    ids
      ..removeAt(from)
      ..insert(to, method.id);
    await _ref.read(cashSettingsGatewayProvider).orderMethods(ids);
    _ref.invalidate(acceptedMethodsProvider);
    await _ref.read(acceptedMethodsProvider.future);
  }

  /// Pone o cambia la impresora de tickets del centro; con `null`, la quita.
  Future<void> saveTicketPrinter(TicketPrinterSetup? printer) async {
    await _ref.read(cashSettingsGatewayProvider).saveTicketPrinter(printer);
    _ref.invalidate(ticketPrinterSetupProvider);
  }

  /// Si desde este dispositivo se puede imprimir en una impresora con esa dirección.
  bool reachesPrinter(String? host) =>
      _ref.read(ticketPrintingProvider).reaches(host);

  /// Imprime un ticket de prueba en esa impresora, esté guardada o no. Lanza
  /// `TicketNotPrinted`, además, si el ticket no llega a ella.
  Future<void> printSample(TicketPrinterSetup printer) async {
    final sample = await _ref
        .read(cashSettingsGatewayProvider)
        .sampleTicket(printer.roll);
    await _ref.read(ticketPrintingProvider).print(sample, host: printer.host);
  }
}
