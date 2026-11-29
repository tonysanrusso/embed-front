import '../model/center_rules.dart';

/// Las reglas del centro sobre sus citas. Las operaciones lanzan `SettingsFailure`.
abstract interface class CenterRulesGateway {
  Future<BookingRules> bookingRules();

  /// Guarda las reglas de reserva y devuelve cómo han quedado.
  Future<BookingRules> saveBookingRules(BookingRules rules);

  /// Meses que vale un cuestionario de salud completo: mientras tanto, en cada visita la
  /// clienta solo confirma si algo ha cambiado.
  Future<int> questionnaireMonths();

  Future<int> saveQuestionnaireMonths(int months);
}
