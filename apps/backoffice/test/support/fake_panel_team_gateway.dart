import 'package:embed_backoffice/features/platform/domain/model/panel_member.dart';
import 'package:embed_backoffice/features/platform/domain/model/panel_team_failure.dart';
import 'package:embed_backoffice/features/platform/domain/port/panel_team_gateway.dart';

/// El equipo del panel, de mentira: como el servidor, lo guarda y lo devuelve.
class FakePanelTeamGateway implements PanelTeamGateway {
  final members = <PanelMember>[
    PanelMember(
      id: 'marta',
      fullName: 'Marta Salas',
      email: 'marta@embed.test',
      superadmin: true,
      active: true,
      lastLoginAt: DateTime(2026, 12, 1, 9, 30),
    ),
    const PanelMember(
      id: 'irene',
      fullName: 'Irene Campos',
      email: 'irene@embed.test',
      superadmin: false,
      active: true,
    ),
  ];

  /// Si el correo de invitación sale.
  bool emailGoesOut = true;

  /// Lo que falla al cargar y al cambiar algo.
  PanelTeamFailure? listFailure;
  PanelTeamFailure? saveFailure;

  final reissued = <String>[];

  @override
  Future<List<PanelMember>> list() async {
    final failure = listFailure;
    if (failure != null) {
      throw failure;
    }
    return List.of(members);
  }

  @override
  Future<PanelInvitation> invite(NewPanelMember member) async {
    _mayFail();
    final email = member.email.trim().toLowerCase();
    if (members.any((existing) => existing.email == email)) {
      throw const PanelTeamFailure(PanelTeamFailureReason.emailTaken);
    }
    final added = PanelMember(
      id: 'nueva-${members.length}',
      fullName: member.fullName.trim(),
      email: email,
      superadmin: member.superadmin,
      active: true,
    );
    members.add(added);
    return PanelInvitation(member: added, sent: emailGoesOut);
  }

  @override
  Future<void> setActive(String id, {required bool active}) async {
    _mayFail();
    final index = members.indexWhere((member) => member.id == id);
    final member = members[index];
    members[index] = PanelMember(
      id: member.id,
      fullName: member.fullName,
      email: member.email,
      superadmin: member.superadmin,
      active: active,
      lastLoginAt: member.lastLoginAt,
    );
  }

  @override
  Future<PanelInvitation> reissueInvitation(String id) async {
    _mayFail();
    reissued.add(id);
    return PanelInvitation(
      member: members.firstWhere((member) => member.id == id),
      sent: emailGoesOut,
    );
  }

  void _mayFail() {
    final failure = saveFailure;
    if (failure != null) {
      throw failure;
    }
  }
}
