/// Un tramo en el que el centro está abierto, en minutos desde la medianoche.
class OpeningSlot {
  const OpeningSlot({required this.opens, required this.closes});

  final int opens;
  final int closes;

  /// Cierra después de abrir.
  bool get valid => closes > opens;

  @override
  bool operator ==(Object other) =>
      other is OpeningSlot && other.opens == opens && other.closes == closes;

  @override
  int get hashCode => Object.hash(opens, closes);
}

/// Unos tramos de un mismo día valen si cada uno cierra después de abrir y no se pisan.
/// Dos pueden tocarse: de 9 a 13 y de 13 a 20.
bool slotsValid(List<OpeningSlot> slots) {
  final ordered = [...slots]..sort((a, b) => a.opens.compareTo(b.opens));
  for (final (index, slot) in ordered.indexed) {
    if (!slot.valid || (index > 0 && slot.opens < ordered[index - 1].closes)) {
      return false;
    }
  }
  return true;
}

/// Esos tramos con uno más a continuación del último, que es lo que hace falta para un
/// horario partido; `null` si ya no cabe en el día.
List<OpeningSlot>? slotsWithExtra(List<OpeningSlot> slots) {
  const lastMinute = 23 * 60 + 59;
  final opens = slots.isEmpty ? 9 * 60 : slots.last.closes + 120;
  if (opens >= lastMinute) {
    return null;
  }
  final closes = opens + 240 > lastMinute ? lastMinute : opens + 240;
  return [...slots, OpeningSlot(opens: opens, closes: closes)];
}

/// El horario normal del centro: qué días abre y en qué tramos. Un día sin tramos está
/// cerrado; uno con horario partido tiene dos.
class WeekHours {
  WeekHours(Map<int, List<OpeningSlot>> days)
    : _days = {
        for (final day in weekdays)
          day: List.unmodifiable(
            [...?days[day]]..sort((a, b) => a.opens.compareTo(b.opens)),
          ),
      };

  /// De lunes (1) a domingo (7), como en el calendario.
  static const weekdays = [1, 2, 3, 4, 5, 6, 7];

  /// Lo que se propone al abrir un día en un centro que aún no abre ninguno.
  static const _usual = OpeningSlot(opens: 9 * 60, closes: 18 * 60);

  final Map<int, List<OpeningSlot>> _days;

  List<OpeningSlot> slotsOf(int day) => _days[day]!;

  bool opensOn(int day) => slotsOf(day).isNotEmpty;

  /// Ese día vale: sus tramos cierran después de abrir y no se pisan.
  bool dayValid(int day) => slotsValid(slotsOf(day));

  /// Se puede guardar así.
  bool get valid => weekdays.every(dayValid);

  /// El primer día que abre, del que se copia el horario a los demás; `null` si no abre
  /// ninguno.
  int? get firstOpenDay => weekdays.where(opensOn).firstOrNull;

  WeekHours withDay(int day, List<OpeningSlot> slots) =>
      WeekHours({..._days, day: slots});

  /// Abre un día con el horario de otro que ya abra o, si no hay ninguno, con el habitual.
  WeekHours opening(int day) {
    final model = firstOpenDay;
    return withDay(day, model == null ? const [_usual] : slotsOf(model));
  }

  WeekHours closing(int day) => withDay(day, const []);

  /// Pone el horario de un día a todos los demás que abren. Los cerrados siguen cerrados.
  WeekHours copying(int from) => WeekHours({
    for (final day in weekdays)
      day: opensOn(day) ? slotsOf(from) : const <OpeningSlot>[],
  });

  @override
  bool operator ==(Object other) =>
      other is WeekHours &&
      weekdays.every((day) {
        final mine = slotsOf(day);
        final theirs = other.slotsOf(day);
        return mine.length == theirs.length &&
            Iterable<int>.generate(mine.length)
                .every((index) => mine[index] == theirs[index]);
      });

  @override
  int get hashCode => Object.hashAll([
    for (final day in weekdays) Object.hashAll(slotsOf(day)),
  ]);
}
