/// Gestor de identidades donde las administradoras ponen su usuario y su contraseña.
abstract interface class IdentityProvider {
  /// Pide a la persona que se identifique y devuelve su token de identidad.
  ///
  /// Devuelve `null` si abandona sin identificarse. El token solo sirve para vincular el
  /// dispositivo o abrir la sesión, y no se conserva.
  Future<String?> signIn();
}
