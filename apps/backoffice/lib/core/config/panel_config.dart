/// Direcciones de los servicios con los que habla el panel.
///
/// Se fijan al compilar con `--dart-define`. Los valores por defecto son los del entorno
/// local de desarrollo (back en el 8081, Keycloak en el 8080).
class PanelConfig {
  const PanelConfig({
    required this.apiBaseUrl,
    required this.identityIssuer,
    required this.identityClientId,
  });

  static const fromEnvironment = PanelConfig(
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
      defaultValue: 'embed-backoffice',
    ),
  );

  /// Dirección del back, sin barra final.
  final String apiBaseUrl;

  /// Realm del gestor de identidades donde se identifica el equipo de la plataforma.
  final String identityIssuer;

  /// Cliente público del panel en el gestor de identidades.
  final String identityClientId;
}
