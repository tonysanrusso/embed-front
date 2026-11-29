/// Las alertas activas de la ficha de una clienta: alergias, contraindicaciones y respuestas
/// del cuestionario marcadas como importantes. Solo existe si tiene alguna.
class ClientAlerts {
  const ClientAlerts({required this.descriptions}) : unknown = false;

  /// Sin conexión no se puede saber si tiene alertas: se pregunta igual, por si acaso.
  const ClientAlerts.unknown() : descriptions = const [], unknown = true;

  /// No se ha podido consultar si las tiene.
  final bool unknown;

  /// Lo que dice cada alerta. Vacía para quien no tiene permiso clínico: sabe que existen,
  /// pero no su contenido.
  final List<String> descriptions;

  /// Quien las mira puede leerlas.
  bool get readable => descriptions.isNotEmpty;
}
