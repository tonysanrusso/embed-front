import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/center_rules.dart';
import 'settings_ports.dart';

// No se descarta al dejar de mirarlo: guardar lleva su tiempo y, al acabar, todavía tiene
// que poner al día lo que se ve.
final centerRulesEditorProvider = Provider<CenterRulesEditor>(
  CenterRulesEditor.new,
);

/// Cambia las reglas del centro sobre sus citas. Las operaciones lanzan `SettingsFailure`
/// y devuelven cómo ha quedado lo guardado.
class CenterRulesEditor {
  const CenterRulesEditor(this._ref);

  final Ref _ref;

  Future<BookingRules> saveBookingRules(BookingRules rules) async {
    final saved = await _ref
        .read(centerRulesGatewayProvider)
        .saveBookingRules(rules);
    _ref.invalidate(bookingRulesProvider);
    return saved;
  }

  Future<int> saveQuestionnaireMonths(int months) async {
    final saved = await _ref
        .read(centerRulesGatewayProvider)
        .saveQuestionnaireMonths(months);
    _ref.invalidate(questionnaireMonthsProvider);
    return saved;
  }
}
