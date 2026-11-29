/// Cómo se rellena un campo de la nota de una sesión.
enum NoteFieldKind {
  /// Texto corto.
  text,

  /// Un número, con decimales si hace falta.
  number,

  /// Una opción de una lista.
  select,

  /// Un producto con su lote, escrito a mano.
  productLot,
}

/// Un campo de la plantilla de notas de un servicio: la potencia de un láser, el fototipo…
class SessionNoteField {
  const SessionNoteField({
    required this.label,
    required this.kind,
    required this.mandatory,
    this.options = const [],
  });

  /// Su nombre, que es también con lo que se guarda su valor.
  final String label;
  final NoteFieldKind kind;

  /// Las opciones de un campo de lista; vacía en los demás.
  final List<String> options;

  /// Sin él la nota no se puede dar por terminada.
  final bool mandatory;

  /// Lo escrito vale para este campo. Un número admite coma o punto decimal.
  bool accepts(String value) => switch (kind) {
    NoteFieldKind.text || NoteFieldKind.productLot => true,
    NoteFieldKind.select => options.contains(value),
    NoteFieldKind.number => double.tryParse(value.replaceAll(',', '.')) != null,
  };
}
