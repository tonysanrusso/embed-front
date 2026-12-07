import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/app_version.dart';
import '../domain/model/panel_member.dart';
import '../domain/model/panel_team_failure.dart';
import '../domain/model/platform_failure.dart';
import '../domain/port/app_versions_gateway.dart';
import '../domain/port/panel_team_gateway.dart';

// Puerto de la configuración de la plataforma. Quién lo implementa se decide en la raíz de
// composición (lib/app/composition.dart), y los tests ponen su doble.

final appVersionsGatewayProvider = Provider<AppVersionsGateway>(
  (ref) =>
      throw UnimplementedError('appVersionsGatewayProvider sin implementación'),
);

/// La versión mínima de la app en cada sitio.
final appVersionsProvider = FutureProvider.autoDispose<List<AppVersion>>(
  (ref) => ref.watch(appVersionsGatewayProvider).list(),
);

final appVersionsEditorProvider = Provider<AppVersionsEditor>(
  AppVersionsEditor.new,
);

/// Cambia la versión mínima y espera a ver cómo queda. Lanza `PlatformFailure` solo si el
/// cambio no se hace: que luego no llegue la lista lo dice ella.
class AppVersionsEditor {
  const AppVersionsEditor(this._ref);

  final Ref _ref;

  Future<void> setMinimum(AppKind kind, String minimum) async {
    await _ref
        .read(appVersionsGatewayProvider)
        .setMinimum(kind, minimum.trim());
    try {
      _ref.invalidate(appVersionsProvider);
      await _ref.read(appVersionsProvider.future);
    } on PlatformFailure {
      // Lo dice la lista, con su «Reintentar».
    }
  }
}

// Puerto del equipo de la plataforma, que se decide en el mismo sitio.
final panelTeamGatewayProvider = Provider<PanelTeamGateway>(
  (ref) =>
      throw UnimplementedError('panelTeamGatewayProvider sin implementación'),
);

/// Quién entra al panel.
final panelTeamProvider = FutureProvider.autoDispose<List<PanelMember>>(
  (ref) => ref.watch(panelTeamGatewayProvider).list(),
);

final panelTeamEditorProvider = Provider<PanelTeamEditor>(PanelTeamEditor.new);

/// Da y quita el acceso al panel, y espera a ver cómo queda el equipo. Lanza
/// `PanelTeamFailure` solo si el cambio no se hace: que luego no llegue la lista lo dice
/// ella, y así nadie repite una invitación que ya ha salido.
class PanelTeamEditor {
  const PanelTeamEditor(this._ref);

  final Ref _ref;

  Future<PanelInvitation> invite(NewPanelMember member) async {
    final invitation = await _ref.read(panelTeamGatewayProvider).invite(member);
    await _reload();
    return invitation;
  }

  Future<void> setActive(String id, {required bool active}) async {
    await _ref.read(panelTeamGatewayProvider).setActive(id, active: active);
    await _reload();
  }

  Future<PanelInvitation> reissueInvitation(String id) =>
      _ref.read(panelTeamGatewayProvider).reissueInvitation(id);

  Future<void> _reload() async {
    try {
      _ref.invalidate(panelTeamProvider);
      await _ref.read(panelTeamProvider.future);
    } on PanelTeamFailure {
      // Lo dice la lista, con su «Reintentar».
    }
  }
}
