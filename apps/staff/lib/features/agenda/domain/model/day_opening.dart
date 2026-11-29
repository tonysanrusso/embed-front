import 'minute_span.dart';

/// Si el centro abre un día, y si no, por qué.
enum DayOpeningKind {
  open,

  /// Ese día de la semana no abre.
  closed,

  /// Lo cubre un cierre puntual: inventario, vacaciones.
  closure,

  /// Es un feriado en el que el centro no abre.
  holiday,
}

/// Lo que el centro hace un día: si abre, a qué horas y qué tiene ese día de particular.
class DayOpening {
  const DayOpening({
    required this.kind,
    this.hours = const [],
    this.ownHours = false,
    this.occasion,
  });

  final DayOpeningKind kind;

  /// Los tramos en los que abre, en orden; vacía si no abre.
  final List<MinuteSpan> hours;

  /// Abre con un horario propio de esa fecha, y no con el de su día de la semana.
  final bool ownHours;

  /// Cómo se llama lo que ese día tiene de particular: el motivo del cierre, el del horario
  /// propio o el nombre del feriado, abra o no. `null` en un día corriente.
  final String? occasion;

  bool get open => kind == DayOpeningKind.open;

  /// Desde que abre el primer tramo hasta que cierra el último; `null` si no abre.
  MinuteSpan? get span =>
      hours.isEmpty ? null : MinuteSpan(hours.first.start, hours.last.end);
}
