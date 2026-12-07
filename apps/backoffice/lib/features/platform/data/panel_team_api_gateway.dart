import 'package:embed_backoffice_api/embed_backoffice_api.dart' as dto;
import 'package:embed_shared/api/api_failure.dart';

import '../../../core/api/panel_client.dart';
import '../domain/model/panel_member.dart';
import '../domain/model/panel_team_failure.dart';
import '../domain/port/panel_team_gateway.dart';

/// El equipo de la plataforma, contra la API del panel.
class PanelTeamApiGateway implements PanelTeamGateway {
  const PanelTeamApiGateway(this._client);

  // Códigos de error del back (tabla de backoffice-api.yaml) que el panel distingue.
  static const _reasons = {
    'ERR-PLT-404': PanelTeamFailureReason.gone,
    'ERR-PLT-409': PanelTeamFailureReason.emailTaken,
    'ERR-PLT-4091': PanelTeamFailureReason.notPending,
    'ERR-PLT-4222': PanelTeamFailureReason.self,
    'ERR-CORE-400': PanelTeamFailureReason.invalid,
    'ERR-CORE-403': PanelTeamFailureReason.forbidden,
  };

  final PanelClient _client;

  @override
  Future<List<PanelMember>> list() => _guarded(() async {
    final users = await _client.send(
      (api) => api.getBackofficeUsersApi().listPlatformUsers(),
    );
    return [for (final user in users) _member(user)];
  });

  @override
  Future<PanelInvitation> invite(NewPanelMember member) => _guarded(
    () async => _invitation(
      await _client.send(
        (api) => api.getBackofficeUsersApi().invitePlatformUser(
          platformUserInviteRequest: dto.PlatformUserInviteRequest(
            email: member.email.trim().toLowerCase(),
            fullName: member.fullName.trim(),
            role: member.superadmin
                ? dto.PlatformUserRole.SUPERADMIN
                : dto.PlatformUserRole.SUPPORT,
          ),
        ),
      ),
    ),
  );

  @override
  Future<void> setActive(String id, {required bool active}) => _guarded(
    () => _client.send(
      (api) => api.getBackofficeUsersApi().changePlatformUserStatus(
        id: id,
        platformUserStatusRequest: dto.PlatformUserStatusRequest(
          active: active,
        ),
      ),
    ),
  );

  @override
  Future<PanelInvitation> reissueInvitation(String id) => _guarded(
    () async => _invitation(
      await _client.send(
        (api) =>
            api.getBackofficeUsersApi().reissuePlatformUserInvitation(id: id),
      ),
    ),
  );

  static PanelInvitation _invitation(dto.PlatformUserInvitedResponse invited) =>
      PanelInvitation(
        member: _member(invited.user),
        sent: invited.invitationSent,
      );

  static PanelMember _member(dto.PlatformUserResponse user) => PanelMember(
    id: user.id,
    fullName: user.fullName,
    email: user.email,
    superadmin: user.role == dto.PlatformUserRole.SUPERADMIN,
    active: user.active,
    lastLoginAt: user.lastLoginAt?.toLocal(),
  );

  static Future<T> _guarded<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on ApiUnreachable {
      throw const PanelTeamFailure(PanelTeamFailureReason.unreachable);
    } on ApiRejection catch (rejection) {
      throw PanelTeamFailure(
        _reasons[rejection.code] ?? PanelTeamFailureReason.unexpected,
      );
    } on ApiFailure {
      throw const PanelTeamFailure(PanelTeamFailureReason.unexpected);
    }
  }
}
