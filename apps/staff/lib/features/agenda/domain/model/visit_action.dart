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

  /// La cita se cancela y su hueco queda libre.
  cancel,
}
