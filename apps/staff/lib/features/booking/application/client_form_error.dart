/// Lo que le falta al alta rápida de una clienta para poder enviarse.
enum ClientFormError {
  /// Falta el nombre.
  nameRequired,

  /// El teléfono no lleva prefijo de país o no es un número de teléfono.
  phoneInvalid,
}
