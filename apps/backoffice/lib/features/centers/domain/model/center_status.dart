/// En qué está un centro con la plataforma. En prueba y activo puede hacer todo;
/// suspendido, solo consultar; bloqueado, nada.
enum CenterStatus { trial, active, suspended, blocked }

/// Lo que le vence a un centro, según en qué está con la plataforma.
mixin CenterDeadline {
  /// Con cuántos días de margen se avisa de que algo vence.
  static const _soonDays = 7;

  CenterStatus get status;

  /// Cuándo acaba su prueba, y hasta cuándo ha pagado.
  DateTime? get trialEndsOn;
  DateTime? get paidUntil;

  /// La fecha que manda según su estado: en prueba, cuándo acaba; si no, hasta cuándo ha
  /// pagado.
  DateTime? get until => status == CenterStatus.trial ? trialEndsOn : paidUntil;

  /// Los días que faltan para [until] desde [today]; negativo si ya pasó, y `null` si no
  /// tiene fecha.
  int? daysLeft(DateTime today) => switch (until) {
    null => null,
    final until => DateTime.utc(
      until.year,
      until.month,
      until.day,
    ).difference(DateTime.utc(today.year, today.month, today.day)).inDays,
  };

  /// Pide atención: puede usar la plataforma y lo suyo vence en una semana o ya venció.
  bool needsAttention(DateTime today) =>
      (status == CenterStatus.trial || status == CenterStatus.active) &&
      switch (daysLeft(today)) {
        null => false,
        final days => days <= _soonDays,
      };
}
