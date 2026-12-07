import 'agenda_entry_state.dart';
import 'minute_span.dart';

/// Un servicio de una cita, tal y como ocupa la columna de su profesional.
class AgendaEntry {
  const AgendaEntry({
    required this.appointmentId,
    required this.lineId,
    required this.span,
    required this.serviceName,
    required this.state,
    this.clientName,
    this.professionalName,
    this.waits = const [],
  });

  /// La cita a la que pertenece: es lo que se abre al tocarlo.
  final String appointmentId;
  final String lineId;

  /// Desde que empieza el servicio hasta que acaba, sin la limpieza: lo previsto, o hasta
  /// su fin real si terminó antes.
  final MinuteSpan span;

  final String serviceName;
  final AgendaEntryState state;

  /// `null` si es una clienta de paso o si su ficha se suprimió.
  final String? clientName;

  /// Quién lo hace. Solo se dice donde la columna no es la suya: en la de un espacio.
  final String? professionalName;

  /// Fases de espera de un servicio por fases: la profesional queda libre en ellas.
  final List<MinuteSpan> waits;

  /// El mismo servicio en otro estado.
  AgendaEntry withState(AgendaEntryState state) => AgendaEntry(
    appointmentId: appointmentId,
    lineId: lineId,
    span: span,
    serviceName: serviceName,
    state: state,
    clientName: clientName,
    professionalName: professionalName,
    waits: waits,
  );
}
