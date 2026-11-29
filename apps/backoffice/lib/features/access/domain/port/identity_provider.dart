/// Gestor de identidades donde el equipo de la plataforma pone su usuario y su contraseña.
abstract interface class IdentityProvider {
  /// Pide a la persona que se identifique y devuelve su token de identidad.
  ///
  /// Devuelve `null` si abandona sin identificarse. El token solo sirve para abrir la
  /// sesión, y no se conserva. Lanza un `AccessFailure` si la identificación falla.
  Future<String?> signIn();
}
