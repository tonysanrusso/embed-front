/// Direcciones de los servicios con los que habla la app.
///
/// Se fijan al compilar con `--dart-define`. Los valores por defecto son los del entorno
/// local de desarrollo (back en el 8081, Keycloak en el 8080).
class AppConfig {
  const AppConfig({
    required this.apiBaseUrl,
    required this.identityIssuer,
    required this.identityClientId,
  });

  static const fromEnvironment = AppConfig(
    apiBaseUrl: String.fromEnvironment(
      'EMBED_API_URL',
      defaultValue: 'http://localhost:8081',
    ),
    identityIssuer: String.fromEnvironment(
      'EMBED_IDENTITY_ISSUER',
      defaultValue: 'http://localhost:8080/realms/embed',
    ),
    identityClientId: String.fromEnvironment(
      'EMBED_IDENTITY_CLIENT_ID',
      defaultValue: 'embed-app',
    ),
  );

  /// Dirección del back, sin barra final.
  final String apiBaseUrl;

  /// Realm del gestor de identidades donde se identifican las administradoras.
  final String identityIssuer;

  /// Cliente público de la app en el gestor de identidades.
  final String identityClientId;
}
