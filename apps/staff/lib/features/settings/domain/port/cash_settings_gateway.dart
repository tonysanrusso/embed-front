import '../model/accepted_method.dart';
import '../model/cash_rules.dart';

/// Lo que el centro configura de su caja. Las operaciones lanzan `SettingsFailure`.
abstract interface class CashSettingsGateway {
  Future<CashRules> rules();

  /// Guarda las reglas y devuelve cómo han quedado.
  Future<CashRules> saveRules(CashRules rules);

  /// Los métodos de pago del país, en el orden en que la caja los ofrece.
  Future<List<AcceptedMethod>> methods();

  /// Acepta un método de pago, o deja de aceptarlo. El centro se queda al menos con uno.
  Future<void> setMethod(String methodId, {required bool enabled});

  /// Pone los métodos de pago, todos de una vez, en el orden en que la caja los ofrece.
  Future<void> orderMethods(List<String> methodIds);
}
