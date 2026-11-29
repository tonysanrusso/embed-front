/// Resultado de preguntar al servidor qué citas han cambiado.
class AgendaChanges {
  const AgendaChanges({required this.cursor, required this.changed});

  /// Lo que hay que enviar en la siguiente consulta para seguir desde aquí.
  final String cursor;

  /// Alguna cita se ha creado o ha cambiado desde la consulta anterior.
  final bool changed;
}
