import '../model/panel_user.dart';

/// La sesión del panel en el servidor. Abrirla lanza un `AccessFailure`.
abstract interface class SessionGateway {
  /// Abre la sesión con el token de identidad y devuelve de quién es. Desde entonces las
  /// demás operaciones van con su token de acceso.
  Future<PanelUser> open(String identityToken);

  /// Cierra la sesión en este navegador: se olvida el token de acceso.
  void close();

  /// Avisa cada vez que el servidor dice que el token de acceso ya no vale: ha caducado.
  Stream<void> get expired;
}
