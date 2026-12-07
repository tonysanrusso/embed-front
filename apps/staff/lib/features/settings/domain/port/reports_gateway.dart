import '../model/activity_entry.dart';
import '../model/clinical_access.dart';
import '../model/report.dart';

/// Los informes del centro y su registro de accesos a las fichas clínicas. Las
/// operaciones lanzan `SettingsFailure`.
abstract interface class ReportsGateway {
  /// Qué día es hoy en la sede.
  Future<DateTime> today();

  /// El informe de ese bloque en ese periodo.
  Future<Report> report(ReportQuery query);

  /// Descarga el mismo informe en Excel a un fichero temporal y devuelve dónde ha
  /// quedado.
  Future<String> fetchExport(ReportQuery query);

  /// Borra el fichero temporal de una descarga.
  Future<void> discard(String path);

  /// Quién ha visto qué de la ficha clínica de quién, del más reciente al más antiguo,
  /// de página en página.
  Future<ClinicalAccessPage> clinicalAccesses({required int page});

  /// Un tramo del registro de actividad del centro, del más reciente al más antiguo.
  /// [since]: solo lo ocurrido desde ese momento; sin él, todo.
  /// [employeeId]: solo lo que hizo esa persona del centro; sin él, lo de todos.
  Future<ActivityPage> activity({
    required int page,
    DateTime? since,
    String? employeeId,
  });
}
