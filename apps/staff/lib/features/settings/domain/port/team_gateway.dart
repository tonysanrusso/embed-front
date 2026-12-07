import '../model/team_member.dart';

/// El equipo del centro. Las operaciones lanzan `SettingsFailure`.
abstract interface class TeamGateway {
  Future<TeamSheet> sheet();

  /// Da de alta a alguien. Si administra, le llega una invitación a su correo.
  Future<TeamMember> add(TeamMemberData data);

  /// Sustituye la ficha de alguien y devuelve cómo ha quedado.
  Future<TeamMember> save(String id, TeamMemberData data);

  /// Pone o cambia el PIN de alguien: de 4 a 6 cifras, y distinto del de las demás.
  Future<void> setPin(String id, String pin);

  /// Los servicios que tiene marcados esa persona, estén en uso o no.
  Future<Set<String>> servicesOf(String id);

  /// La deja con esos servicios y ninguno más; devuelve con cuáles queda.
  Future<Set<String>> setServices(String id, Set<String> serviceIds);

  /// Añade un nivel de profesional, por encima de los que ya hay.
  Future<void> addLevel(String name);

  Future<void> renameLevel(String id, String name);

  /// Sube o baja un nivel un sitio: -1, hacia el más básico; 1, hacia el más alto.
  Future<void> moveLevel(String id, int step);

  /// Quita un nivel. No se puede mientras lo tenga alguien que trabaja aquí.
  Future<void> removeLevel(String id);

  /// Cuántas citas por venir tiene alguien con algún servicio suyo sin empezar.
  Future<int> upcomingAppointments(String id);

  /// Pasa a [to] las citas por venir de [fromId]. Las que no caben se quedan como
  /// estaban y vuelven con su motivo.
  Future<HandoverResult> handOver(String fromId, TeamMember to);
}
