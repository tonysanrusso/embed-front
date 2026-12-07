import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/team_member.dart';
import 'settings_ports.dart';

// No se descarta al dejar de mirarlo: guardar lleva su tiempo y, al acabar, todavía tiene
// que poner al día lo que se ve.
final teamEditorProvider = Provider<TeamEditor>(TeamEditor.new);

/// Cambia el equipo del centro. Las operaciones lanzan `SettingsFailure`.
class TeamEditor {
  const TeamEditor(this._ref);

  final Ref _ref;

  /// Da de alta a alguien y devuelve su ficha, ya con su identificador.
  Future<TeamMember> add(TeamMemberData data) async {
    final added = await _ref.read(teamGatewayProvider).add(data);
    _ref.invalidate(teamSheetProvider);
    return added;
  }

  /// Guarda la ficha de alguien y devuelve cómo ha quedado.
  Future<TeamMember> save(String id, TeamMemberData data) async {
    final saved = await _ref.read(teamGatewayProvider).save(id, data);
    _ref.invalidate(teamSheetProvider);
    return saved;
  }

  /// Dice qué servicios hace alguien; devuelve con cuáles queda.
  Future<Set<String>> setServices(String id, Set<String> serviceIds) async {
    final saved = await _ref
        .read(teamGatewayProvider)
        .setServices(id, serviceIds);
    _ref.invalidate(memberServicesProvider(id));
    // La ficha de cada servicio dice quién lo hace: ya no vale la que hubiera.
    _ref.invalidate(serviceSheetProvider);
    return saved;
  }

  Future<void> addLevel(String name) async {
    await _ref.read(teamGatewayProvider).addLevel(name);
    _ref.invalidate(teamSheetProvider);
  }

  Future<void> moveLevel(String id, int step) async {
    await _ref.read(teamGatewayProvider).moveLevel(id, step);
    _ref.invalidate(teamSheetProvider);
    // Los precios por nivel del catálogo van en este orden.
    _ref.invalidate(catalogProvider);
  }

  Future<void> renameLevel(String id, String name) async {
    await _ref.read(teamGatewayProvider).renameLevel(id, name);
    _ref.invalidate(teamSheetProvider);
  }

  Future<void> removeLevel(String id) async {
    await _ref.read(teamGatewayProvider).removeLevel(id);
    _ref.invalidate(teamSheetProvider);
  }

  /// Pasa a [to] las citas por venir de [fromId] y dice cuáles no han cabido.
  Future<HandoverResult> handOver(String fromId, String toId) async {
    final sheet = await _ref.read(teamSheetProvider.future);
    final to = sheet.members.firstWhere((member) => member.id == toId);
    final result = await _ref.read(teamGatewayProvider).handOver(fromId, to);
    // Las que queden son otras: se vuelven a contar.
    _ref.invalidate(upcomingAppointmentsProvider(fromId));
    return result;
  }

  /// Le pone un PIN a alguien.
  Future<void> setPin(String id, String pin) async {
    await _ref.read(teamGatewayProvider).setPin(id, pin);
    _ref.invalidate(teamSheetProvider);
  }
}
