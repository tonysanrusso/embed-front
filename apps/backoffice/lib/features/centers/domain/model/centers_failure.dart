/// Por qué no ha salido algo de los centros.
enum CentersFailureReason {
  /// No se ha llegado al servidor.
  unreachable,

  /// Ese correo ya es el de acceso de quien administra otro centro: ni se crea el centro
  /// ni se le cambia el correo a nadie.
  emailTaken,

  /// El país elegido ya no está en uso en la plataforma.
  countryUnknown,

  /// El servidor no acepta esos datos.
  invalid,

  /// Quien tiene la sesión no puede hacer eso: es cosa de un superadmin.
  forbidden,

  /// Esa persona ya no administra el centro: se le ha desactivado o ha dejado de serlo.
  administratorGone,

  /// Ya ha entrado con su correo: la invitación le obligaría a cambiar una contraseña que
  /// ya tiene.
  invitationAccepted,

  /// El centro ya no existe: lo ha eliminado otra persona, o esta misma hace un momento.
  centerGone,

  /// Lo escrito para confirmar la eliminación no es el nombre del centro.
  nameMismatch,

  unexpected,
}

class CentersFailure implements Exception {
  const CentersFailure(this.reason);

  final CentersFailureReason reason;

  @override
  String toString() => 'CentersFailure(${reason.name})';
}
