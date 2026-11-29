/// Por qué un día no tiene ninguna hora: el centro no abre.
class ClosedDay {
  const ClosedDay({required this.holiday, this.occasion});

  /// Es un feriado; si no, un cierre o un día que la semana da por cerrado.
  final bool holiday;

  /// El nombre del feriado o el motivo del cierre, si se le dio.
  final String? occasion;
}
