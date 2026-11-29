/// El momento actual en la sede: qué día es allí y qué hora.
class BranchMoment {
  const BranchMoment({required this.day, required this.minuteOfDay});

  /// El día de hoy en la sede (medianoche UTC de esa fecha).
  final DateTime day;

  /// Minutos transcurridos desde la medianoche de la sede.
  final int minuteOfDay;
}
