import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/clinical_record.dart';
import 'clients_ports.dart';

// No se descarta al dejar de mirarlo: tras guardar todavía tiene que poner al día la ficha.
final clinicalEditorProvider = Provider<ClinicalEditor>(ClinicalEditor.new);

/// Anota en la ficha clínica de una clienta y pone al día lo que se está viendo de ella.
/// Las operaciones lanzan `ClientsFailure`.
class ClinicalEditor {
  const ClinicalEditor(this._ref);

  final Ref _ref;

  /// Anota una alergia o una contraindicación.
  Future<void> addAlert(
    String clientId, {
    required AlertKind kind,
    required String description,
  }) async {
    await _ref
        .read(clientsGatewayProvider)
        .addAlert(clientId, kind: kind, description: description.trim());
    _changed(clientId);
  }

  /// Retira una alerta anotada a mano.
  Future<void> removeAlert(String clientId, String alertId) async {
    await _ref.read(clientsGatewayProvider).removeAlert(alertId);
    _changed(clientId);
  }

  /// Anota una prueba de alergia.
  Future<void> addAllergyTest(String clientId, AllergyTest test) async {
    await _ref.read(clientsGatewayProvider).addAllergyTest(clientId, test);
    _changed(clientId);
  }

  void _changed(String clientId) {
    _ref.invalidate(clinicalRecordProvider(clientId));
    _ref.invalidate(clientHasAlertsProvider(clientId));
  }
}
