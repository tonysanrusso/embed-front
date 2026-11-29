import 'session_note_field.dart';

/// La nota de la sesión de un servicio: lo que su profesional deja escrito al finalizarlo.
/// Con plantilla, los campos que el centro ha definido para ese servicio; siempre, además,
/// unas observaciones libres.
class SessionNote {
  const SessionNote({
    required this.fields,
    required this.values,
    required this.complete,
    this.observations,
  });

  /// Los campos de la plantilla del servicio, en su orden. Vacía si no tiene plantilla.
  final List<SessionNoteField> fields;

  /// Lo ya guardado en cada campo, por su nombre.
  final Map<String, String> values;

  /// Las observaciones ya guardadas; `null` si no hay.
  final String? observations;

  /// Ya se dio por terminada.
  final bool complete;

  /// Con [values] y [observations] la nota se puede dar por terminada: no falta ningún
  /// campo obligatorio, lo escrito vale para su campo y no está vacía.
  bool completableWith(Map<String, String> values, String observations) {
    final written = _written(values);
    return valid(values) &&
        fields.every(
          (field) => !field.mandatory || written.containsKey(field.label),
        ) &&
        (written.isNotEmpty || observations.trim().isNotEmpty);
  }

  /// Lo escrito en [values] vale para sus campos, aunque falten otros: se puede guardar a
  /// medias.
  bool valid(Map<String, String> values) {
    final written = _written(values);
    return fields.every((field) {
      final value = written[field.label];
      return value == null || field.accepts(value);
    });
  }

  /// Hay algo escrito que merezca guardarse.
  bool anythingIn(Map<String, String> values, String observations) =>
      _written(values).isNotEmpty || observations.trim().isNotEmpty;

  /// [values] tal como se guardan: sin los campos vacíos y con los números con punto
  /// decimal, se escribieran con coma o con punto.
  Map<String, String> toSave(Map<String, String> values) {
    final numeric = {
      for (final field in fields)
        if (field.kind == NoteFieldKind.number) field.label,
    };
    return {
      for (final MapEntry(:key, :value) in _written(values).entries)
        key: numeric.contains(key) ? value.replaceAll(',', '.') : value,
    };
  }

  static Map<String, String> _written(Map<String, String> values) => {
    for (final MapEntry(:key, :value) in values.entries)
      if (value.trim().isNotEmpty) key: value.trim(),
  };
}
