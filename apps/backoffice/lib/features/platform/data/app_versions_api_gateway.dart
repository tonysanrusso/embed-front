import 'package:embed_backoffice_api/embed_backoffice_api.dart' as dto;
import 'package:embed_shared/api/api_failure.dart';

import '../../../core/api/panel_client.dart';
import '../domain/model/app_version.dart';
import '../domain/model/platform_failure.dart';
import '../domain/port/app_versions_gateway.dart';

/// La versión mínima de la app, contra la API del panel.
class AppVersionsApiGateway implements AppVersionsGateway {
  const AppVersionsApiGateway(this._client);

  // Códigos de error del back (tabla de backoffice-api.yaml) que el panel distingue.
  static const _reasons = {
    'ERR-PLT-4221': PlatformFailureReason.invalid,
    'ERR-CORE-400': PlatformFailureReason.invalid,
    'ERR-CORE-403': PlatformFailureReason.forbidden,
  };

  final PanelClient _client;

  @override
  Future<List<AppVersion>> list() => _guarded(() async {
    final versions = await _client.send(
      (api) => api.getBackofficeAppVersionsApi().listAppVersions(),
    );
    return [
      for (final version in versions)
        AppVersion(
          kind: switch (version.platform) {
            dto.AppVersionPlatform.ANDROID => AppKind.tablet,
            dto.AppVersionPlatform.WEB => AppKind.web,
          },
          minimum: version.minSupportedVersion,
        ),
    ];
  });

  @override
  Future<void> setMinimum(AppKind kind, String minimum) => _guarded(
    () => _client.send(
      (api) => api.getBackofficeAppVersionsApi().setMinimumAppVersion(
        platform: switch (kind) {
          AppKind.tablet => dto.AppVersionPlatform.ANDROID,
          AppKind.web => dto.AppVersionPlatform.WEB,
        },
        appVersionRequest: dto.AppVersionRequest(minSupportedVersion: minimum),
      ),
    ),
  );

  static Future<T> _guarded<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on ApiUnreachable {
      throw const PlatformFailure(PlatformFailureReason.unreachable);
    } on ApiRejection catch (rejection) {
      throw PlatformFailure(
        _reasons[rejection.code] ?? PlatformFailureReason.unexpected,
      );
    } on ApiFailure {
      throw const PlatformFailure(PlatformFailureReason.unexpected);
    }
  }
}
