import 'package:oidc/oidc.dart';

/// Identificación con OpenID Connect (Authorization Code con PKCE) contra un emisor. Es lo
/// que comparten la app del personal y el panel; cada uno dice a dónde se vuelve.
class OidcSignIn {
  OidcSignIn({
    required this.issuer,
    required this.clientId,
    required this.redirectUri,
  });

  final String issuer;
  final String clientId;

  /// A dónde devuelve el emisor tras identificarse.
  final Uri redirectUri;

  /// El gestor ya preparado; `null` hasta que uno se prepara bien.
  OidcUserManager? _manager;

  /// Abre la identificación y devuelve el token; `null` si se cierra sin identificarse.
  /// Lanza lo que lance la librería.
  Future<String?> call() async {
    final manager = await _ready();
    // `login` obliga a teclear la contraseña cada vez: no debe entrar sola la última
    // persona que se identificó en ese navegador.
    final user = await manager.loginAuthorizationCodeFlow(
      promptOverride: const ['login'],
    );
    final token = user?.token.accessToken;
    await manager.forgetUser();
    return token;
  }

  /// Un gestor que no ha podido prepararse (el emisor no respondía) no sirve más: la
  /// librería recuerda ese fallo y lo repetiría siempre. No se guarda, y el siguiente
  /// intento empieza con otro.
  Future<OidcUserManager> _ready() async {
    final ready = _manager;
    if (ready != null) {
      return ready;
    }
    final manager = OidcUserManager.lazy(
      discoveryDocumentUri: OidcUtils.getOpenIdConfigWellKnownUri(
        Uri.parse(issuer),
      ),
      clientCredentials: OidcClientAuthentication.none(clientId: clientId),
      // El token de identidad no se guarda: solo abre la sesión.
      store: OidcMemoryStore(),
      settings: OidcUserManagerSettings(
        redirectUri: redirectUri,
        scope: const ['openid', 'email'],
        options: const OidcPlatformSpecificOptions(
          web: OidcPlatformSpecificOptions_Web(
            navigationMode:
                OidcPlatformSpecificOptions_Web_NavigationMode.popup,
          ),
        ),
      ),
    );
    await manager.init();
    return _manager = manager;
  }
}
