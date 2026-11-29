import 'week_hours.dart';

/// Lo que se sale del horario de una profesional unos días.
enum StaffExceptionKind {
  vacation,
  leave,
  dayOff,

  /// Esos días hace otro turno en lugar del suyo.
  shiftChange,

  /// Un rato de más que se suma a su horario.
  extraHours;

  /// No viene en todo el día.
  bool get absence => this == vacation || this == leave || this == dayOff;
}

/// Una ausencia o un cambio, tal como se apunta.
class StaffExceptionData {
  const StaffExceptionData({
    required this.from,
    required this.to,
    required this.kind,
    this.shiftId,
    this.extra,
    this.reason,
  });

  final DateTime from;

  /// El último día, incluido.
  final DateTime to;
  final StaffExceptionKind kind;

  /// El turno que hace: solo, y siempre, en un cambio de turno.
  final String? shiftId;

  /// El rato de más: solo, y siempre, en unas horas de más.
  final OpeningSlot? extra;
  final String? reason;

  bool get valid =>
      !to.isBefore(from) &&
      (kind == StaffExceptionKind.shiftChange) == (shiftId != null) &&
      (kind == StaffExceptionKind.extraHours) == (extra != null) &&
      (extra?.valid ?? true);
}

/// Una ausencia o un cambio ya apuntado.
class StaffException {
  const StaffException({required this.id, required this.data});

  final String id;
  final StaffExceptionData data;
}

/// Las ausencias y los cambios de una profesional que quedan por delante.
class StaffExceptions {
  const StaffExceptions({required this.today, required this.upcoming});

  /// El día de hoy en la sede.
  final DateTime today;

  /// Los que no han acabado todavía, del más cercano al más lejano.
  final List<StaffException> upcoming;
}
