/// Qué se vio de una ficha clínica.
enum ClinicalResource { record, document, questionnaire, note, photo }

/// Una vez que alguien abrió la ficha clínica de una clienta, o algo de ella.
class ClinicalAccess {
  const ClinicalAccess({
    required this.id,
    required this.resource,
    required this.at,
    this.employeeName,
    this.clientName,
  });

  final String id;
  final ClinicalResource resource;

  /// Cuándo, en la hora de quien mira.
  final DateTime at;

  /// Quién lo vio; `null` si ya no consta su nombre.
  final String? employeeName;

  /// De quién; `null` si su ficha se suprimió.
  final String? clientName;
}

/// Un tramo del registro de accesos, del más reciente al más antiguo.
class ClinicalAccessPage {
  const ClinicalAccessPage({required this.accesses, required this.hasMore});

  final List<ClinicalAccess> accesses;

  /// Quedan más antiguos por pedir.
  final bool hasMore;
}
