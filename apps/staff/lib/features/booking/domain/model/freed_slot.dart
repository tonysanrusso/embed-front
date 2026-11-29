/// El hueco que deja una cita al cancelarse o al moverse a otra hora.
class FreedSlot {
  const FreedSlot({
    required this.day,
    required this.startMinute,
    required this.endMinute,
    required this.professionalByService,
  });

  final DateTime day;

  /// En minutos desde la medianoche de la sede.
  final int startMinute;
  final int endMinute;

  /// Quién hacía cada servicio de la cita que lo ha dejado.
  final Map<String, String> professionalByService;

  /// Sigue por delante: un hueco que ya ha empezado no le sirve a quien espera.
  bool isAhead({required DateTime today, required int nowMinute}) {
    final ahead = _date(day).compareTo(_date(today));
    return ahead > 0 || (ahead == 0 && startMinute > nowMinute);
  }

  /// La cita se ha movido a una hora que pisa la que tenía: el hueco no queda libre.
  bool stillTakenAt({required DateTime day, required int startMinute}) =>
      _date(day) == _date(this.day) &&
      startMinute < endMinute &&
      startMinute + (endMinute - this.startMinute) > this.startMinute;

  /// El día sin su hora ni su zona: unos vienen de la sede y otros de un selector.
  static DateTime _date(DateTime day) =>
      DateTime.utc(day.year, day.month, day.day);
}
