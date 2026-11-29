import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/client_authorization.dart';
import '../domain/model/client_draft.dart';
import '../domain/model/client_tag.dart';
import 'client_search_controller.dart';
import 'clients_ports.dart';

// No se descarta al dejar de mirarlo: guardar lleva su tiempo y, al acabar, todavía tiene
// que poner al día la lista y la ficha.
final clientEditorProvider = Provider<ClientEditor>(ClientEditor.new);

/// Guarda los datos de una clienta y pone al día lo que ya se estaba viendo de ella: la
/// lista y su ficha. Las operaciones lanzan `ClientsFailure`.
class ClientEditor {
  const ClientEditor(this._ref);

  final Ref _ref;

  /// Da de alta una clienta y devuelve su identificador.
  Future<String> register(ClientDraft draft) async {
    final id = await _ref.read(clientsGatewayProvider).register(draft);
    await _refreshList();
    return id;
  }

  /// Rectifica los datos de una clienta.
  Future<void> update(String clientId, ClientDraft draft) async {
    await _ref.read(clientsGatewayProvider).update(clientId, draft);
    _ref.invalidate(clientProfileProvider(clientId));
    await _refreshList();
  }

  /// Devuelve en dinero parte del saldo a favor de una clienta, o todo.
  Future<void> refundCredit(
    String clientId, {
    required double amount,
    required String methodId,
  }) async {
    await _ref
        .read(clientsGatewayProvider)
        .refundCredit(clientId, amount: amount, methodId: methodId);
    _ref.invalidate(clientCreditProvider(clientId));
  }

  /// Crea una etiqueta, que queda ofrecida a todas las clientas.
  Future<ClientTag> createTag({required String name, int? color}) async {
    final tag = await _ref
        .read(clientsGatewayProvider)
        .createTag(name: name, color: color);
    _ref.invalidate(clientTagsProvider);
    return tag;
  }

  /// Cambia una etiqueta, que también cambia en las fichas que la llevan.
  Future<void> updateTag(ClientTag tag) async {
    await _ref.read(clientsGatewayProvider).updateTag(tag);
    _ref.invalidate(clientTagsProvider);
    _ref.invalidate(clientProfileProvider);
  }

  /// Fusiona dos fichas de la misma clienta y pone al día la que queda, que ha recibido
  /// datos e historial de la otra.
  Future<void> merge({
    required String keepId,
    required String duplicateId,
  }) async {
    await _ref
        .read(clientsGatewayProvider)
        .merge(keepId: keepId, duplicateId: duplicateId);
    _ref.invalidate(clientProfileProvider(duplicateId));
    _ref.invalidate(clientProfileProvider(keepId));
    _ref.invalidate(clientAttendanceProvider(keepId));
    _ref.invalidate(clientAuthorizationsProvider(keepId));
    _ref.invalidate(clientCreditProvider(keepId));
    _ref.invalidate(clientHasAlertsProvider(keepId));
    _ref.invalidate(clinicalRecordProvider(keepId));
    await _refreshList();
  }

  /// Justifica una falta de una clienta, con su motivo.
  Future<void> justifyIncident(
    String clientId,
    String incidentId,
    String reason,
  ) async {
    await _ref.read(clientsGatewayProvider).justifyIncident(incidentId, reason);
    _ref.invalidate(clientAttendanceProvider(clientId));
    await _ref.read(clientAttendanceProvider(clientId).future);
  }

  /// Apunta lo que la clienta dice ahora de una autorización; si es menor de edad, con
  /// quien responde con ella.
  Future<void> answerAuthorization(
    String clientId,
    AuthorizationKind kind, {
    required bool accepted,
    AuthorizationGuardian? guardian,
  }) async {
    await _ref
        .read(clientsGatewayProvider)
        .answerAuthorization(
          clientId,
          kind,
          accepted: accepted,
          guardian: guardian,
        );
    _ref.invalidate(clientAuthorizationsProvider(clientId));
    await _ref.read(clientAuthorizationsProvider(clientId).future);
  }

  /// Suprime los datos personales de una clienta, que deja de salir en la lista.
  Future<void> suppress(String clientId) async {
    await _ref.read(clientsGatewayProvider).suppress(clientId);
    await _refreshList();
  }

  /// Vuelve a buscar lo mismo: el nombre o el teléfono que se ve en la lista ha cambiado.
  Future<void> _refreshList() {
    final search = _ref.read(clientSearchControllerProvider.notifier);
    return search.search(_ref.read(clientSearchControllerProvider).text);
  }
}
