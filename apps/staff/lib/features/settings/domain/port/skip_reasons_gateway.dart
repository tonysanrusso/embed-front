import '../model/skip_reasons.dart';

/// Los motivos que el centro ofrece al saltarse un paso de una cita. Las operaciones
/// lanzan `SettingsFailure`.
abstract interface class SkipReasonsGateway {
  /// Los que se ofrecen hoy.
  Future<List<SkipReasonEntry>> reasons();

  /// Añade uno a ese paso; si ya estuvo y se quitó, lo recupera.
  Future<void> add(SkipStep step, String description);

  Future<void> rename(String id, String description);

  /// Deja de ofrecerse. Lo que ya se apuntó con él no cambia.
  Future<void> remove(String id);
}
