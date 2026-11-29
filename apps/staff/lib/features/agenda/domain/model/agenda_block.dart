import 'minute_span.dart';

/// Un bloqueo de agenda de una profesional (reunión, formación), con su motivo.
class AgendaBlock {
  const AgendaBlock({
    required this.id,
    required this.span,
    required this.reason,
  });

  final String id;
  final MinuteSpan span;
  final String reason;
}
