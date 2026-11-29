/// Motivo por el que el servidor deja de admitir la sesión, haga lo que haga la pantalla.
enum SessionCut {
  /// El dispositivo se ha desvinculado del centro: hay que vincularlo de nuevo.
  deviceUnlinked,

  /// La persona se ha desactivado o sus roles han cambiado: tiene que volver a entrar.
  employeeChanged,

  /// El token de acceso ha caducado.
  expired,

  /// El centro está bloqueado: no se puede usar la app.
  centerBlocked,
}
