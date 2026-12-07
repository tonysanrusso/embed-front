import 'agenda_block.dart';
import 'agenda_entry.dart';

/// Un espacio del centro (cabina, sillón, consultorio) en la vista del día por espacio:
/// qué servicios lo ocupan y cuándo está bloqueado.
class AgendaRoom {
  const AgendaRoom({
    required this.id,
    required this.name,
    required this.entries,
    required this.blocks,
    this.color,
  });

  final String id;
  final String name;

  /// Su color, como 0xAARRGGBB; `null` si no tiene.
  final int? color;

  /// Los servicios que se hacen en él, por hora, cada uno con quién lo hace.
  final List<AgendaEntry> entries;

  /// Cuándo no se puede usar (una avería, una reforma). Se llevan desde Ajustes.
  final List<AgendaBlock> blocks;
}
