import 'dart:developer' as developer;

import 'package:embed_shared/identity/oidc_sign_in.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import '../domain/model/access_failure.dart';
import '../domain/port/identity_provider.dart';

/// Identificación en Keycloak con OpenID Connect (Authorization Code con PKCE).
///
/// En la tablet abre el navegador del sistema y vuelve a la app por su esquema propio; en
/// la web abre una ventana y vuelve por `redirect.html`. Pide la contraseña cada vez: el
/// dispositivo es compartido.
class KeycloakIdentityProvider implements IdentityProvider {
  KeycloakIdentityProvider({required String issuer, required String clientId})
    : _signIn = OidcSignIn(
        issuer: issuer,
        clientId: clientId,
        redirectUri: kIsWeb
            ? Uri.base.resolve('redirect.html')
            : Uri.parse(_nativeRedirectUri),
      );

  // Tiene que coincidir con `oidcRedirectScheme` en android/app/build.gradle.kts y con
  // las redirecciones del cliente `embed-app` en el realm.
  static const _nativeRedirectUri = 'com.embed.app:/oauth2redirect';

  final OidcSignIn _signIn;

  @override
  Future<String?> signIn() async {
    try {
      return await _signIn();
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
