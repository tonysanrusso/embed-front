import 'package:embed_backoffice_api/embed_backoffice_api.dart' as dto;
import 'package:embed_shared/api/api_failure.dart';

import '../../../core/api/panel_client.dart';
import '../domain/model/access_failure.dart';
import '../domain/model/panel_user.dart';
import '../domain/port/session_gateway.dart';

/// La sesión del panel, contra su API.
class SessionApiGateway implements SessionGateway {
  const SessionApiGateway(this._client);

  // Códigos de error del back (tabla de backoffice-api.yaml).
  static const _notPanelUser = 'ERR-PLT-401';
  static const _tokenNotValid = 'ERR-CORE-401';

  final PanelClient _client;

  @override
  Future<PanelUser> open(String identityToken) async {
    _client.setIdentityToken(identityToken);
    try {
      final session = await _client.send(
        (api) => api.getBackofficeAuthApi().openSession(),
      );
      _client.setAccessToken(session.accessToken);
      return PanelUser(
        id: session.user.id,
        fullName: session.user.fullName,
        superadmin: session.user.role == dto.PlatformUserRole.SUPERADMIN,
      );
    } on ApiRejection catch (rejection) {
      throw AccessFailure(
        rejection.code == _notPanelUser
            ? AccessFailureReason.notPanelUser
            : AccessFailureReason.unexpected,
      );
    } on ApiUnreachable {
      throw const AccessFailure(AccessFailureReason.unreachable);
    } on ApiFailure {
      throw const AccessFailure(AccessFailureReason.unexpected);
    } finally {
      // Solo sirve para abrir la sesión: no se conserva.
      _client.setIdentityToken(null);
    }
  }

  @override
  void close() => _client.setAccessToken(null);

  @override
  Stream<void> get expired =>
      _client.rejections.where((rejection) => rejection.code == _tokenNotValid);
}
