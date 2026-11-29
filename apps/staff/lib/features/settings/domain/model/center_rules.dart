/// Cómo se calcula el adelanto que se pide a quien acumula faltas.
enum NoShowDepositKind {
  /// Un importe.
  fixed,

  /// Un porcentaje del total de la cita.
  percent,
}

/// La regla de adelanto por faltas, tal como se escribe: lo que aún no se ha dicho falta.
class NoShowRule {
  const NoShowRule({this.count, this.months, this.kind, this.value});

  /// Faltas o cancelaciones tardías sin justificar que la activan.
  final int? count;

  /// En cuántos meses recientes se cuentan.
  final int? months;
  final NoShowDepositKind? kind;

  /// El importe, o el porcentaje de la cita.
  final double? value;

  /// Tiene sus cuatro datos, y valen: encendida los necesita todos.
  bool get complete {
    final count = this.count;
    final months = this.months;
    final value = this.value;
    return count != null &&
        count >= 1 &&
        months != null &&
        months >= 1 &&
        months <= 60 &&
        kind != null &&
        value != null &&
        value > 0 &&
        (kind != NoShowDepositKind.percent || value <= 100);
  }

  @override
  bool operator ==(Object other) =>
      other is NoShowRule &&
      other.count == count &&
      other.months == months &&
      other.kind == kind &&
      other.value == value;

  @override
  int get hashCode => Object.hash(count, months, kind, value);
}

/// Lo que el centro decide de sus reservas: la rejilla de la agenda, cuándo una
/// cancelación es tardía, cuánto se guarda un hueco pendiente de adelanto, la regla por
/// faltas y los recordatorios.
class BookingRules {
  const BookingRules({
    required this.slotMinutes,
    required this.lateCancellationHours,
    required this.depositHoldHours,
    required this.noShowEnabled,
    required this.noShow,
    required this.remindersEnabled,
    required this.reminderMinute,
  });

  /// Los pasos de rejilla que el centro puede elegir, en minutos.
  static const slotSteps = [5, 10, 15, 20, 30, 60];

  /// Cada cuánto puede empezar una cita.
  final int slotMinutes;

  /// Con menos antelación, cancelar cuenta como tardío; `null` mientras no se escribe.
  final int? lateCancellationHours;

  /// Horas que se guarda el hueco de una cita que espera su adelanto.
  final int? depositHoldHours;

  /// A quien acumula faltas se le pide adelanto aunque el servicio no lo pida.
  final bool noShowEnabled;
  final NoShowRule noShow;

  /// El centro recuerda sus citas la víspera.
  final bool remindersEnabled;

  /// A qué hora sale el recordatorio, en minutos desde la medianoche de la sede.
  final int reminderMinute;

  bool get valid {
    final late = lateCancellationHours;
    final hold = depositHoldHours;
    return late != null &&
        late >= 0 &&
        late <= 720 &&
        hold != null &&
        hold >= 1 &&
        hold <= 720 &&
        (!noShowEnabled || noShow.complete);
  }

  @override
  bool operator ==(Object other) =>
      other is BookingRules &&
      other.slotMinutes == slotMinutes &&
      other.lateCancellationHours == lateCancellationHours &&
      other.depositHoldHours == depositHoldHours &&
      other.noShowEnabled == noShowEnabled &&
      other.noShow == noShow &&
      other.remindersEnabled == remindersEnabled &&
      other.reminderMinute == reminderMinute;

  @override
  int get hashCode => Object.hash(
    slotMinutes,
    lateCancellationHours,
    depositHoldHours,
    noShowEnabled,
    noShow,
    remindersEnabled,
    reminderMinute,
  );
}

/// Los meses que puede valer un cuestionario de salud completo.
bool validQuestionnaireMonths(int? months) =>
    months != null && months >= 1 && months <= 120;
