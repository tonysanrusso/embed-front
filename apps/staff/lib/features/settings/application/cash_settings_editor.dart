import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/accepted_method.dart';
import '../domain/model/cash_rules.dart';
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
}
