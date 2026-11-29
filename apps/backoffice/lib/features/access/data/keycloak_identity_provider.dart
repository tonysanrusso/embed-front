import 'dart:developer' as developer;

import 'package:oidc/oidc.dart';

import '../domain/model/access_failure.dart';
import '../domain/port/identity_provider.dart';

/// Identificación en Keycloak con OpenID Connect (Authorization Code con PKCE). Abre una
/// ventana y vuelve por `redirect.html`.
class KeycloakIdentityProvider implements IdentityProvider {
  KeycloakIdentityProvider({required String issuer, required String clientId})
    : _manager = OidcUserManager.lazy(
        discoveryDocumentUri: OidcUtils.getOpenIdConfigWellKnownUri(
          Uri.parse(issuer),
        ),
        clientCredentials: OidcClientAuthentication.none(clientId: clientId),
        // El token de identidad no se guarda en el navegador: solo abre la sesión.
        store: OidcMemoryStore(),
        settings: OidcUserManagerSettings(
          redirectUri: Uri.base.resolve('redirect.html'),
          scope: const ['openid', 'email'],
          options: const OidcPlatformSpecificOptions(
            web: OidcPlatformSpecificOptions_Web(
              navigationMode:
                  OidcPlatformSpecificOptions_Web_NavigationMode.popup,
            ),
          ),
        ),
      );

  final OidcUserManager _manager;
  Future<void>? _ready;

  @override
  Future<String?> signIn() async {
    try {
      await (_ready ??= _manager.init());
      // `login` obliga a teclear la contraseña cada vez: quien entra en el panel puede
      // con todos los centros, y no debe entrar sola la última persona que se identificó
      // en ese navegador.
      final user = await _manager.loginAuthorizationCodeFlow(
        promptOverride: const ['login'],
      );
      final token = user?.token.accessToken;
      await _manager.forgetUser();
      return token;
    } on Object catch (error, stackTrace) {
      developer.log(
        'No se ha completado la identificación',
        name: 'embed.panel.access',
        error: error,
        stackTrace: stackTrace,
      );
      throw const AccessFailure(AccessFailureReason.identityFailed);
    }
  }
}
