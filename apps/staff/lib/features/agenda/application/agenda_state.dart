import '../domain/model/agenda_day.dart';
import '../domain/model/agenda_failure.dart';

/// Lo que muestra la vista del día de la agenda.
class AgendaState {
  const AgendaState({
    this.today,
    this.day,
    this.schedule,
    this.nowMinute,
    this.loading = false,
    this.failure,
  });

  /// El día de hoy en la sede; `null` mientras arranca.
  final DateTime? today;

  /// El día que se está viendo.
  final DateTime? day;

  /// La agenda de [day]; `null` hasta que llega por primera vez.
  final AgendaDay? schedule;

  /// La hora actual en la sede, en minutos desde su medianoche.
  final int? nowMinute;

  /// Se está cargando un día que aún no se había mostrado.
  final bool loading;

  /// Por qué no se ha podido cargar el día.
  final AgendaFailure? failure;

  /// Se está viendo el día de hoy.
  bool get showingToday => day != null && day == today;
}
