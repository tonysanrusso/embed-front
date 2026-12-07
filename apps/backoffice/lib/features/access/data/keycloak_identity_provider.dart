import 'dart:developer' as developer;

import 'package:embed_shared/identity/oidc_sign_in.dart';

import '../domain/model/access_failure.dart';
import '../domain/port/identity_provider.dart';

/// Identificación en Keycloak con OpenID Connect (Authorization Code con PKCE). Abre una
/// ventana y vuelve por `redirect.html`. Pide la contraseña cada vez: quien entra en el
/// panel puede con todos los centros.
class KeycloakIdentityProvider implements IdentityProvider {
  KeycloakIdentityProvider({required String issuer, required String clientId})
    : _signIn = OidcSignIn(
        issuer: issuer,
        clientId: clientId,
        redirectUri: Uri.base.resolve('redirect.html'),
      );

  final OidcSignIn _signIn;

  @override
  Future<String?> signIn() async {
    try {
      return await _signIn();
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
