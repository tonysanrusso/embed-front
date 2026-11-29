/// De qué va un informe.
enum ReportBlock { sales, professionals, agenda, clients, compliance, cash }

/// Qué mide una cifra o una columna, para escribirla.
enum ReportUnit { money, count, percent, hours, text }

/// Una cifra del informe, con la misma cifra en el periodo anterior.
class ReportMetric {
  const ReportMetric({
    required this.label,
    required this.unit,
    required this.value,
    required this.previous,
  });

  final String label;
  final ReportUnit unit;
  final double value;
  final double previous;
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

/// Un informe de un periodo, comparado con el periodo anterior de la misma duración.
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
}

/// Qué informe se pide: de qué y de cuándo a cuándo, con los dos días incluidos.
typedef ReportQuery = ({ReportBlock block, DateTime from, DateTime to});

/// Un periodo de los que se eligen con un toque.
enum ReportSpan {
  today,
  week,
  month,
  lastMonth;

  /// Sus dos días, si hoy es [today]. La semana empieza en lunes.
  ({DateTime from, DateTime to}) around(DateTime today) => switch (this) {
    ReportSpan.today => (from: today, to: today),
    ReportSpan.week => (
      from: today.subtract(Duration(days: today.weekday - DateTime.monday)),
      to: today,
    ),
    ReportSpan.month => (from: DateTime(today.year, today.month), to: today),
    ReportSpan.lastMonth => (
      from: DateTime(today.year, today.month - 1),
      // El día cero de un mes es el último del anterior.
      to: DateTime(today.year, today.month, 0),
    ),
  };
}
