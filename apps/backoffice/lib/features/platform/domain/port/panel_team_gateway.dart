import '../model/panel_member.dart';

/// El equipo de la plataforma: quién entra al panel. Solo lo lleva un superadmin.
abstract interface class PanelTeamGateway {
  Future<List<PanelMember>> list();

  /// Da acceso a alguien y le envía la invitación para que fije su contraseña.
  Future<PanelInvitation> invite(NewPanelMember member);

  /// Quita o devuelve el acceso al panel.
  Future<void> setActive(String id, {required bool active});

  /// Vuelve a enviar la invitación a quien aún no ha entrado.
  Future<PanelInvitation> reissueInvitation(String id);
}
