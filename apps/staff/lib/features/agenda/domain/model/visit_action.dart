/// Lo que recepción hace con la visita de una cita desde su detalle.
enum VisitAction {
  /// La clienta confirma que viene.
  confirm,

  /// Se confirmó por error: vuelve a estar sin confirmar.
  unconfirm,

  /// La clienta ha llegado al centro.
  arrive,

  /// Se marcó como llegada por error: vuelve a como estaba, reservada o confirmada.
  undoArrival,

  /// La clienta no se ha presentado: su hueco queda libre y cuenta como falta.
  noShow,

  /// La clienta ha avisado de que no viene. Si avisa con menos antelación de la que pide
  /// el centro, cuenta como falta.
  cancelByClient,

  /// La cita se registró por error, está repetida o el centro no puede atenderla. Nunca
  /// cuenta como falta, y lleva siempre su motivo.
  cancelByCenter,

  /// La clienta ya estaba en el centro y se va sin que se le haga nada: la visita entera
  /// queda como no realizada, con un solo motivo.
  leaveUnserved,
}
