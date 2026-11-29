/// Cómo se rellena un campo de las notas de una sesión.
enum NoteFieldKind {
  text,
  number,

  /// Una opción de una lista.
  select,

  /// Un producto con su lote.
  productLot,
}

/// Lo que le falta a un campo para poder guardarse.
enum NoteFieldFlaw {
  noLabel,

  /// De lista, necesita sus opciones, escritas y distintas.
  options,
}

bool _sameList<T>(List<T> a, List<T> b) {
  if (a.length != b.length) {
    return false;
  }
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) {
      return false;
    }
  }
  return true;
}

/// Un campo de una plantilla de notas: lo que la profesional apunta al terminar.
class NoteField {
  const NoteField({
    required this.label,
    required this.kind,
    this.options = const [],
    this.required = false,
  });

  /// Uno recién añadido: de texto, y aún sin nombre.
  const NoteField.fresh()
    : label = '',
      kind = NoteFieldKind.text,
      options = const [],
      required = false;

  final String label;
  final NoteFieldKind kind;

  /// Entre qué se elige; solo en uno de lista.
  final List<String> options;

  /// Hay que rellenarlo para terminar el servicio.
  final bool required;

  NoteFieldFlaw? get flaw {
    if (label.trim().isEmpty) {
      return NoteFieldFlaw.noLabel;
    }
    if (kind != NoteFieldKind.select) {
      return null;
    }
    final written = [for (final option in options) option.trim()];
    return written.isEmpty ||
            written.any((option) => option.isEmpty) ||
            written.toSet().length != written.length
        ? NoteFieldFlaw.options
        : null;
  }

  NoteField _with({
    String? label,
    NoteFieldKind? kind,
    List<String>? options,
    bool? required,
  }) => NoteField(
    label: label ?? this.label,
    kind: kind ?? this.kind,
    options: options ?? this.options,
    required: required ?? this.required,
  );

  NoteField withLabel(String label) => _with(label: label);

  NoteField withRequired({required bool required}) => _with(required: required);

  /// Cambia cómo se rellena. Uno de lista empieza con dos opciones por escribir; los
  /// demás no llevan.
  NoteField withKind(NoteFieldKind kind) => kind == this.kind
      ? this
      : _with(
          kind: kind,
          options: kind == NoteFieldKind.select ? const ['', ''] : const [],
        );

  NoteField withNewOption() => _with(options: [...options, '']);

  NoteField withOption(int index, String value) => _with(
    options: [
      for (var i = 0; i < options.length; i++)
        if (i == index) value else options[i],
    ],
  );

  NoteField withoutOption(int index) => _with(
    options: [
      for (var i = 0; i < options.length; i++)
        if (i != index) options[i],
    ],
  );

  /// Como se guarda: sin espacios de más.
  NoteField get clean => _with(
    label: label.trim(),
    options: [for (final option in options) option.trim()],
  );

  @override
  bool operator ==(Object other) =>
      other is NoteField &&
      other.label == label &&
      other.kind == kind &&
      other.required == required &&
      _sameList(other.options, options);

  @override
  int get hashCode =>
      Object.hash(label, kind, required, Object.hashAll(options));
}

/// Una plantilla de notas tal como se escribe: su nombre y sus campos, en orden.
class NoteTemplateData {
  const NoteTemplateData({required this.name, required this.fields});

  final String name;
  final List<NoteField> fields;

  /// Dos campos se llaman igual: al leer la nota no se sabría cuál es cuál.
  bool get repeatedLabels {
    final labels = [
      for (final field in fields)
        if (field.label.trim().isNotEmpty) field.label.trim().toLowerCase(),
    ];
    return labels.toSet().length != labels.length;
  }

  bool get valid =>
      name.trim().isNotEmpty &&
      fields.isNotEmpty &&
      fields.every((field) => field.flaw == null) &&
      !repeatedLabels;

  /// Como se guarda: sin espacios de más.
  NoteTemplateData get clean => NoteTemplateData(
    name: name.trim(),
    fields: [for (final field in fields) field.clean],
  );

  @override
  bool operator ==(Object other) =>
      other is NoteTemplateData &&
      other.name == name &&
      _sameList(other.fields, fields);

  @override
  int get hashCode => Object.hash(name, Object.hashAll(fields));
}

/// Una plantilla de notas del centro.
class NoteTemplate {
  const NoteTemplate({
    required this.id,
    required this.data,
    required this.active,
  });

  final String id;
  final NoteTemplateData data;

  /// `false` si el centro ha dejado de usarla.
  final bool active;
}
