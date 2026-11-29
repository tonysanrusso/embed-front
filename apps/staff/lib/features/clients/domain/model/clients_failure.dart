/// Por qué no ha salido algo de las clientas.
enum ClientsFailureReason {
  /// No se ha llegado al servidor.
  unreachable,

  /// La ficha ya no existe: se fusionó con otra o se suprimió.
  gone,

  /// El número no tiene el formato de ese tipo de documento.
  documentInvalid,

  /// El centro está suspendido: se puede consultar, pero no guardar.
  centerSuspended,

  /// El importe a devolver no vale: cero, o más saldo del que la clienta tiene.
  creditInvalid,

  /// Devolver en efectivo sale del cajón: hace falta la caja abierta.
  cashClosed,

  /// No se suprimen sus datos mientras tenga citas reservadas o en curso.
  openAppointments,

  /// No se suprimen sus datos mientras siga en la lista de espera.
  onWaitlist,

  /// No se suprimen sus datos mientras el centro le deba su saldo a favor.
  hasCredit,

  /// Ya hay otra etiqueta con ese nombre, se ofrezca o no.
  tagNameTaken,

  /// El centro no tiene publicado el texto de esa autorización.
  authorizationTextMissing,

  /// Es menor de edad: la autorización la responde con su madre, padre o tutor.
  guardianRequired,

  unexpected,
}

class ClientsFailure implements Exception {
  const ClientsFailure(this.reason);

  final ClientsFailureReason reason;

  @override
  String toString() => 'ClientsFailure(${reason.name})';
}
