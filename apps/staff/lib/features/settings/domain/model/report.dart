/// De qué va un informe.
enum ReportBlock { sales, professionals, agenda, clients, compliance, cash }

/// Qué mide una cifra o una columna, para escribirla.
enum ReportUnit { money, count, percent, hours, text }

/// Una cifra del informe, con la misma cifra en el periodo con el que se compara.
class ReportMetric {
  const ReportMetric({
    required this.label,
    required this.unit,
    required this.value,
    required this.previous,
    this.headline = false,
  });

  final String label;
  final ReportUnit unit;
  final double value;
  final double previous;

  /// Es de las principales del informe: las que dicen cómo va el centro de un vistazo.
  final bool headline;

  /// Cuánto ha cambiado respecto a antes, en tanto por ciento: 25 si ha subido una cuarta
  /// parte. `null` si antes no había nada con lo que comparar, o si no ha cambiado.
  double? get change => previous == 0 || value == previous
      ? null
      : (value - previous) / previous.abs() * 100;
}

/// Una tabla de detalle. Cada fila lleva una celda por columna: un texto, un número o
/// nada.
class ReportTable {
  const ReportTable({
    required this.title,
    required this.columns,
    required this.rows,
  });

  final String title;
  final List<({String label, ReportUnit unit})> columns;
  final List<List<Object?>> rows;
}

/// Un informe de un periodo, comparado con el tramo equivalente de antes.
class Report {
  const Report({
    required this.currency,
    required this.previousFrom,
    required this.previousTo,
    required this.metrics,
    required this.tables,
  });

  final String currency;

  /// El periodo con el que se compara.
  final DateTime previousFrom;
  final DateTime previousTo;
  final List<ReportMetric> metrics;
  final List<ReportTable> tables;

  /// Las cifras principales, que se leen primero.
  List<ReportMetric> get headlines => [
    for (final metric in metrics)
      if (metric.headline) metric,
  ];

  /// Las demás, en su orden.
  List<ReportMetric> get details => [
    for (final metric in metrics)
      if (!metric.headline) metric,
  ];
}

/// Qué clase de periodo se mira. De ella depende con cuál se compara: un día, con el mismo
/// día de la semana anterior; una semana o un mes, con los mismos días de la anterior o
/// del anterior; unas fechas sueltas, con las de la misma duración de justo antes.
enum ReportSpan { day, week, month, range }

/// Un periodo del que se pide un informe. Los días van sin hora.
class ReportPeriod {
  const ReportPeriod._(this.span, this.from, this.end, this.to);

  /// El día, la semana o el mes en que cae [day], mirado hasta [today] si todavía no ha
  /// acabado. La semana empieza en lunes.
  factory ReportPeriod.of(
    ReportSpan span,
    DateTime day, {
    required DateTime today,
  }) {
    assert(span != ReportSpan.range, 'Unas fechas sueltas se dan con las dos');
    final (from, end) = switch (span) {
      ReportSpan.day || ReportSpan.range => (day, day),
      ReportSpan.week => (
        _shift(day, DateTime.monday - day.weekday),
        _shift(day, DateTime.sunday - day.weekday),
      ),
      ReportSpan.month => (
        DateTime(day.year, day.month),
        // El día cero de un mes es el último del anterior.
        DateTime(day.year, day.month + 1, 0),
      ),
    };
    return ReportPeriod._(span, from, end, end.isAfter(today) ? today : end);
  }

  /// Unas fechas sueltas, con los dos días incluidos. Si vienen al revés, se queda en el
  /// primero; y no pasan de un año, que es lo más que abarca un informe.
  factory ReportPeriod.range(DateTime from, DateTime to) {
    final last = _shift(from, maxDays - 1);
    final end = to.isBefore(from)
        ? from
        : to.isAfter(last)
        ? last
        : to;
    return ReportPeriod._(ReportSpan.range, from, end, end);
  }

  /// Los días que abarca un informe como mucho.
  static const maxDays = 366;

  final ReportSpan span;

  /// Su primer día.
  final DateTime from;

  /// Su último día de calendario.
  final DateTime end;

  /// Hasta dónde se mira: su último día o, si todavía no ha acabado, hoy.
  final DateTime to;

  /// El de justo antes: el día, la semana o el mes anterior. Unas fechas sueltas no tienen.
  ReportPeriod? earlier({required DateTime today}) => span == ReportSpan.range
      ? null
      : ReportPeriod.of(span, _shift(from, -1), today: today);

  /// El de justo después, si ya ha empezado: no se mira lo que aún no ha pasado.
  ReportPeriod? later({required DateTime today}) {
    final next = _shift(end, 1);
    return span == ReportSpan.range || next.isAfter(today)
        ? null
        : ReportPeriod.of(span, next, today: today);
  }

  /// Cuántos periodos atrás queda del de hoy: 0 si es el de hoy, 1 si es el anterior;
  /// `null` si queda más lejos o son unas fechas sueltas.
  int? ago({required DateTime today}) {
    final next = later(today: today);
    return next == null
        ? (span == ReportSpan.range ? null : 0)
        : next.later(today: today) == null
        ? 1
        : null;
  }

  /// [days] días después, o antes si es negativo. Sin horas no hay cambio de hora que lo
  /// descuadre.
  static DateTime _shift(DateTime day, int days) =>
      DateTime(day.year, day.month, day.day + days);

  @override
  bool operator ==(Object other) =>
      other is ReportPeriod &&
      other.span == span &&
      other.from == from &&
      other.end == end &&
      other.to == to;

  @override
  int get hashCode => Object.hash(span, from, end, to);
}

/// Qué informe se pide: de qué, de qué clase de periodo y de cuándo a cuándo, con los dos
/// días incluidos.
typedef ReportQuery = ({
  ReportBlock block,
  ReportSpan span,
  DateTime from,
  DateTime to,
});
