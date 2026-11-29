import 'package:embed_backoffice/features/platform/domain/model/app_version.dart';
import 'package:embed_backoffice/features/platform/domain/model/platform_failure.dart';
import 'package:embed_backoffice/features/platform/domain/port/app_versions_gateway.dart';

/// La versión mínima de la app, de mentira: como el servidor, la guarda y la devuelve.
class FakeAppVersionsGateway implements AppVersionsGateway {
  final minimums = {AppKind.tablet: '1.0.0', AppKind.web: '1.0.0'};

  /// Lo que falla al cargar y al guardar.
  PlatformFailure? listFailure;
  PlatformFailure? saveFailure;

  @override
  Future<List<AppVersion>> list() async {
    final failure = listFailure;
    if (failure != null) {
      throw failure;
    }
    return [
      for (final MapEntry(key: kind, value: minimum) in minimums.entries)
        AppVersion(kind: kind, minimum: minimum),
    ];
  }

  @override
  Future<void> setMinimum(AppKind kind, String minimum) async {
    final failure = saveFailure;
    if (failure != null) {
      throw failure;
    }
    minimums[kind] = minimum;
  }
}
