/// Por qué no ha salido algo de los ajustes.
enum SettingsFailureReason {
  /// No se ha llegado al servidor.
  unreachable,

  /// El servidor no acepta esos valores.
  invalid,

  /// El documento del contribuyente no tiene el formato del país.
  taxIdInvalid,

  /// Otro centro ya está registrado con ese documento del contribuyente.
  taxIdTaken,

  /// El centro está suspendido: se puede consultar, pero no guardar.
  centerSuspended,

  /// Ese correo ya es el de otra persona que administra un centro.
  emailTaken,

  /// El centro se quedaría sin nadie que lo administre.
  lastAdmin,

  /// El número no vale para ese tipo de documento de identidad.
  documentInvalid,

  /// A esa profesional le quedan citas por delante: no puede dejar de atender.
  hasAppointments,

  /// Ese PIN ya es el de otra persona del centro.
  pinTaken,

  /// Ya hay otro nivel de profesional con ese nombre.
  levelNameTaken,

  /// Ese nivel lo tiene alguien que trabaja aquí: no se puede quitar.
  levelInUse,

  /// Ya hay otro turno con ese nombre.
  shiftNameTaken,

  /// Ese turno está en el horario de alguien que trabaja aquí: no se puede quitar.
  shiftInUse,

  /// Ya hay otra categoría, otro servicio u otro producto con ese nombre.
  catalogNameTaken,

  /// Esa categoría tiene servicios o productos en uso: no se puede quitar.
  categoryInUse,

  /// Ya hay otro espacio, u otra máquina, con ese nombre.
  resourceNameTaken,

  /// Ese espacio o esa máquina lo necesita un servicio que se ofrece: no se puede quitar.
  resourceInUse,

  /// Ya hay otro documento de esa clase con ese nombre.
  templateNameTaken,

  /// Un servicio que se ofrece pide ese documento: no se puede dejar de usar.
  templateInUse,

  /// Ese documento se ha publicado alguna vez: no se descarta, se deja de usar.
  templatePublished,

  /// Ese paso ya tiene un motivo con ese nombre.
  skipReasonTaken,

  /// El archivo de fichas no se puede leer, está vacío o pesa demasiado.
  importFileInvalid,

  /// Al archivo de fichas le faltan las columnas del nombre o del teléfono.
  importColumnsMissing,

  /// El archivo de fichas trae más filas de las que se importan de una vez.
  importTooManyRows,

  unexpected,
}

class SettingsFailure implements Exception {
  const SettingsFailure(this.reason);

  final SettingsFailureReason reason;

  @override
  String toString() => 'SettingsFailure(${reason.name})';
}
