import 'package:package_info_plus/package_info_plus.dart';

import '../domain/model/app_version.dart';
import '../domain/port/installed_app.dart';

/// Lee la versión de la app del paquete instalado (la de `pubspec.yaml` al compilar).
class PackageInstalledApp implements InstalledApp {
  const PackageInstalledApp();

  @override
  Future<AppVersion> version() async =>
      AppVersion.parse((await PackageInfo.fromPlatform()).version);
}
