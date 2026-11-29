import '../model/app_version.dart';

/// La versión mínima de la app, que es configuración de la plataforma.
abstract interface class AppVersionsGateway {
  /// La de cada sitio en el que corre la app.
  Future<List<AppVersion>> list();

  /// Cambia la versión mínima de un sitio. Solo un superadmin.
  Future<void> setMinimum(AppKind kind, String minimum);
}
