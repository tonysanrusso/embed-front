import 'agenda_block.dart';
import 'agenda_entry.dart';
import 'minute_span.dart';
import 'professional.dart';

/// La columna de una profesional en la vista del día.
class AgendaColumn {
  const AgendaColumn({
    required this.professional,
    required this.shifts,
    required this.entries,
    required this.blocks,
  });

  final Professional professional;

  /// Tramos en los que está en turno, ordenados. Fuera de ellos no se le pueden dar citas.
  final List<MinuteSpan> shifts;

  final List<AgendaEntry> entries;
  final List<AgendaBlock> blocks;
}
