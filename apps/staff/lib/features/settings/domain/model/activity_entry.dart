/// Quién hizo algo de lo que queda en el registro.
enum ActivityActor {
  /// Alguien del centro.
  employee,

  /// El equipo de la plataforma, desde su panel.
  platform,

  /// Una tarea automática.
  system,
}

/// Una línea del registro de actividad del centro: quién hizo qué, y cuándo.
class ActivityEntry {
  const ActivityEntry({
    required this.id,
    required this.at,
    required this.actor,
    required this.action,
    this.actorName,
    this.subject,
  });

  final String id;

  /// Cuándo, en la hora de quien mira.
  final DateTime at;
  final ActivityActor actor;

  /// Nombre de quien lo hizo, si fue alguien del centro.
  final String? actorName;

  /// El código de lo que se hizo, tal como lo guarda el servidor: `CASH_SESSION_CLOSED`.
  final String action;

  /// El nombre de lo que se tocó —el servicio, el documento, la persona—, cuando el
  /// cambio lo dejó apuntado.
  final String? subject;
}

/// Un tramo del registro, del más reciente al más antiguo.
class ActivityPage {
  const ActivityPage({required this.entries, required this.hasMore});

  final List<ActivityEntry> entries;

  /// Quedan más antiguos por pedir.
  final bool hasMore;
}

/// De cuándo se mira el registro.
enum ActivityPeriod {
  all,
  today,
  week,
  month;

  /// Desde qué momento cuenta, visto a esa hora; `null` si es todo.
  DateTime? since(DateTime now) {
    final midnight = DateTime(now.year, now.month, now.day);
    return switch (this) {
      all => null,
      today => midnight,
      // Hoy y los seis días de antes; hoy y los veintinueve de antes.
      week => DateTime(now.year, now.month, now.day - 6),
      month => DateTime(now.year, now.month, now.day - 29),
    };
  }
}
