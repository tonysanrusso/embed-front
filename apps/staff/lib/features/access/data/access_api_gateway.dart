import 'package:embed_api/embed_api.dart' as dto;
import 'package:flutter/foundation.dart' show kIsWeb;

import '../../../core/api/api_client.dart';

import 'package:embed_shared/api/api_failure.dart';

import '../domain/model/access_failure.dart';
import '../domain/model/app_version.dart';
import '../domain/model/own_center.dart';
import '../domain/model/pin_roster.dart';
import '../domain/model/session_cut.dart';
import '../domain/model/session_employee.dart';
import '../domain/port/access_gateway.dart';
import 'access_mappers.dart';

/// El acceso contra la API de la app (`/app/auth/**` y `/app/center`).
class AccessApiGateway implements AccessGateway {
  AccessApiGateway(this._client);

  final ApiClient _client;

  // Códigos de la tabla de errores del contrato (app-api.yaml). Si allí cambia uno, cambia
  // aquí: son lo único de lo que depende el comportamiento.
  static const _sessionCuts = {
    'ERR-DEV-401': SessionCut.deviceUnlinked,
    'ERR-STF-4011': SessionCut.employeeChanged,
    'ERR-CORE-401': SessionCut.expired,
    'ERR-CTR-4032': SessionCut.centerBlocked,
  };
  static const _reasons = {
    'ERR-STF-4012': AccessFailureReason.wrongPin,
    'ERR-STF-4031': AccessFailureReason.pinLocked,
    'ERR-STF-401': AccessFailureReason.notAnAdministrator,
    'ERR-STF-4032': AccessFailureReason.currentPinWrong,
    'ERR-STF-4091': AccessFailureReason.pinInUse,
    'ERR-CTR-4031': AccessFailureReason.centerSuspended,
  };
  // Al identificarse, un token que el back no admite no es una sesión caducada.
  static const _identityReasons = {
    'ERR-CORE-401': AccessFailureReason.identityFailed,
  };

  @override
  Stream<SessionCut> get sessionCuts => _client.rejections
      .map((rejection) => _sessionCuts[rejection.code])
      .where((cut) => cut != null)
      .cast<SessionCut>();

  @override
  Future<AppVersion> minSupportedVersion() => _guarded(() async {
    final policy = await _client.send(
      (api) => api.getAppVersionApi().getAppVersionPolicy(
        platform: kIsWeb ? dto.AppPlatform.WEB : dto.AppPlatform.ANDROID,
      ),
    );
    return AppVersion.parse(policy.minSupportedVersion);
  });

  @override
  Future<String> linkDevice({
    required String identityToken,
    required String deviceName,
  }) => _withIdentity(identityToken, () async {
    final linked = await _client.send(
      (api) => api.getAppAuthApi().linkDevice(
        deviceLinkRequest: dto.DeviceLinkRequest(
          deviceName: deviceName,
          deviceType: kIsWeb ? dto.DeviceType.WEB : dto.DeviceType.TABLET,
        ),
      ),
    );
    return linked.deviceToken;
  });

  @override
  Future<SessionEmployee> openAdministratorSession({
    required String identityToken,
    required String deviceToken,
  }) => _withIdentity(identityToken, () async {
    final session = await _client.send(
      (api) => api.getAppAuthApi().openAdministratorSession(
        xDeviceToken: deviceToken,
      ),
    );
    return _remember(session);
  });

  @override
  Future<PinRoster> pinRoster({required String deviceToken}) =>
      _guarded(() async {
        final screen = await _client.send(
          (api) => api.getAppAuthApi().getPinScreen(xDeviceToken: deviceToken),
        );
        return PinRoster(
          centerName: screen.centerName,
          employees: [
            for (final employee in screen.employees) employee.toDomain(),
          ],
        );
      });

  @override
  Future<SessionEmployee> loginWithPin({
    required String deviceToken,
    required String employeeId,
    required String pin,
  }) => _guarded(() async {
    final session = await _client.send(
      (api) => api.getAppAuthApi().loginWithPin(
        xDeviceToken: deviceToken,
        pinLoginRequest: dto.PinLoginRequest(employeeId: employeeId, pin: pin),
      ),
    );
    return _remember(session);
  });

  @override
  Future<OwnCenter> ownCenter() => _guarded(() async {
    final center = await _client.send(
      (api) => api.getAppCenterApi().getOwnCenter(),
    );
    return center.toDomain();
  });

  @override
  Future<void> changeOwnPin({
    required String? currentPin,
    required String newPin,
  }) => _guarded(
    () => _client.send(
      (api) => api.getAppAuthApi().changeOwnPin(
        pinChangeRequest: dto.PinChangeRequest(
          currentPin: currentPin,
          newPin: newPin,
        ),
      ),
    ),
  );

  @override
  void closeSession() => _client.setAccessToken(null);

  SessionEmployee _remember(dto.SessionTokenResponse session) {
    _client.setAccessToken(session.accessToken);
    return session.employee.toDomain();
  }

  Future<T> _withIdentity<T>(
    String identityToken,
    Future<T> Function() action,
  ) async {
    _client.setIdentityToken(identityToken);
    try {
      return await _guarded(action, overrides: _identityReasons);
    } finally {
      _client.setIdentityToken(null);
    }
  }

  /// Traduce los fallos de la API al lenguaje del acceso.
  Future<T> _guarded<T>(
    Future<T> Function() action, {
    Map<String, AccessFailureReason> overrides = const {},
  }) async {
    try {
      return await action();
    } on ApiRejection catch (rejection) {
      final reason =
          overrides[rejection.code] ??
          _reasons[rejection.code] ??
          (_sessionCuts.containsKey(rejection.code)
              ? AccessFailureReason.sessionCut
              : AccessFailureReason.unexpected);
      throw AccessFailure(reason);
    } on ApiUnreachable {
      throw const AccessFailure(AccessFailureReason.unreachable);
    } on ApiUnexpected {
      throw const AccessFailure(AccessFailureReason.unexpected);
    }
  }
}
