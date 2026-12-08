/// Cómo ha quedado la cita después de una acción sobre su visita o sobre uno de sus
/// servicios. Lo dice el servidor.
enum VisitOutcome {
  /// Sigue en pie.
  done,

  /// La canceló la clienta, con la antelación que pide el centro.
  cancelledOnTime,

  /// La canceló la clienta con menos antelación de la que pide el centro: le cuenta como
  /// falta.
  cancelledLate,

  /// La canceló el centro: no cuenta como falta.
  cancelledByCenter,

  /// La clienta no se presentó: le cuenta como falta.
  noShow,

  /// La clienta vino y no se le hizo nada.
  notPerformed;

  /// La cita ya no se va a hacer: sale de la agenda.
  bool get over => this != done;

  /// Deja un hueco que puede servirle a quien espera uno. Cuando la clienta no se
  /// presenta, su hora ya ha pasado.
  bool get freesSlot => over && this != noShow;
}
