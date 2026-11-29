/// Las faltas de una clienta: las veces que no se presentó o canceló con poca antelación.
class ClientAttendance {
  const ClientAttendance({
    required this.total,
    required this.depositRequired,
    this.incidents = const [],
  });

  /// Cada una, de la más reciente a la más antigua.
  final List<AttendanceIncident> incidents;

  /// Las de toda su historia, justificadas o no.
  final int total;

  /// Por sus faltas, su próxima cita exige adelanto.
  final bool depositRequired;
}

/// Una falta: no se presentó, o canceló con poca antelación.
class AttendanceIncident {
  const AttendanceIncident({
    required this.id,
    required this.noShow,
    required this.day,
    this.justification,
  });

  final String id;

  /// No se presentó; si no, canceló o cambió la cita con poca antelación.
  final bool noShow;

  /// El día en que fue, en la sede.
  final DateTime day;

  /// Por qué se justificó; `null` si no está justificada. Justificada sigue en el
  /// historial, pero deja de contar para pedirle adelanto.
  final String? justification;
}
