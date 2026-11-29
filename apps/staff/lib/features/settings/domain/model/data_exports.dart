/// En qué está una copia de datos.
enum DataExportStatus {
  /// Pedida: su archivo se está generando.
  preparing,

  /// Su archivo se puede guardar.
  ready,

  /// No se pudo generar. Se pide otra.
  failed,

  /// Pasó su plazo y su archivo se borró del servidor.
  expired,
}

/// Una copia de datos que alguien pidió: la del centro entero o la de la ficha de una
/// clienta.
class DataExport {
  const DataExport({
    required this.id,
    required this.wholeCenter,
    required this.clientName,
    required this.status,
    required this.fileName,
    required this.sizeBytes,
    required this.requestedBy,
    required this.requestedAt,
    required this.availableUntil,
  });

  final String id;

  /// Es la de todo el centro. Si no, la de una ficha.
  final bool wholeCenter;

  /// De quién es la ficha, si es la de una.
  final String? clientName;
  final DataExportStatus status;

  /// El nombre con el que se guarda: «exportacion-centro-20261120-182000.zip».
  final String fileName;

  /// 0 mientras no está lista.
  final int sizeBytes;

  /// Cómo se llama quien la pidió.
  final String requestedBy;
  final DateTime requestedAt;

  /// Hasta cuándo se puede guardar; `null` mientras no está lista.
  final DateTime? availableUntil;
}

/// Las copias de datos pedidas, la más reciente primero.
class DataExports {
  const DataExports(this.all);

  final List<DataExport> all;

  /// Alguna se está preparando: conviene volver a mirar.
  bool get anyPreparing =>
      all.any((export) => export.status == DataExportStatus.preparing);

  /// Ya se está preparando la del centro entero: no se pide otra.
  bool get centerPreparing => all.any(
    (export) =>
        export.wholeCenter && export.status == DataExportStatus.preparing,
  );
}
