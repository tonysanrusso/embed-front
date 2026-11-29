import 'dart:developer' as developer;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:oidc/oidc.dart';

import '../domain/model/access_failure.dart';
import '../domain/port/identity_provider.dart';

/// Identificación en Keycloak con OpenID Connect (Authorization Code con PKCE).
///
/// En la tablet abre el navegador del sistema y vuelve a la app por su esquema propio; en
/// la web abre una ventana y vuelve por `redirect.html`.
class KeycloakIdentityProvider implements IdentityProvider {
  KeycloakIdentityProvider({required String issuer, required String clientId})
    : _manager = OidcUserManager.lazy(
        discoveryDocumentUri: OidcUtils.getOpenIdConfigWellKnownUri(
          Uri.parse(issuer),
        ),
        clientCredentials: OidcClientAuthentication.none(clientId: clientId),
        // El token de identidad no se guarda en el dispositivo: solo abre la sesión.
        store: OidcMemoryStore(),
        settings: OidcUserManagerSettings(
          redirectUri: kIsWeb
              ? Uri.base.resolve('redirect.html')
              : Uri.parse(_nativeRedirectUri),
          scope: const ['openid', 'email'],
          options: const OidcPlatformSpecificOptions(
            web: OidcPlatformSpecificOptions_Web(
              navigationMode:
                  OidcPlatformSpecificOptions_Web_NavigationMode.popup,
            ),
          ),
        ),
      );

  // Tiene que coincidir con `oidcRedirectScheme` en android/app/build.gradle.kts y con
  // las redirecciones del cliente `embed-app` en el realm.
  static const _nativeRedirectUri = 'com.embed.app:/oauth2redirect';

  final OidcUserManager _manager;
  Future<void>? _ready;

  @override
  Future<String?> signIn() async {
    try {
      await (_ready ??= _manager.init());
      // `login` obliga a teclear la contraseña cada vez: el dispositivo es compartido y
      // no debe entrar sola la última persona que se identificó en el navegador.
      final user = await _manager.loginAuthorizationCodeFlow(
        promptOverride: const ['login'],
      );
      final token = user?.token.accessToken;
      await _manager.forgetUser();
      return token;
    } on Object catch (error, stackTrace) {
      developer.log(
        'No se ha completado la identificación',
        name: 'embed.access',
        error: error,
        stackTrace: stackTrace,
      );
      throw const AccessFailure(AccessFailureReason.identityFailed);
    }
  }
}
