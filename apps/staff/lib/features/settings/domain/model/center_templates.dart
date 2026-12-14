import 'package:embed_shared/templates/template_content.dart';

// Quien conoce los documentos del centro conoce también lo que dicen.
export 'package:embed_shared/templates/template_content.dart';

/// Una versión de un documento.
class TemplateVersion {
  const TemplateVersion({
    required this.number,
    required this.content,
    this.publishedOn,
  });

  final int number;
  final TemplateContent content;

  /// El día de la sede en que se publicó; `null` en un borrador.
  final DateTime? publishedOn;
}

/// Un documento del centro, con la versión que está en uso y su borrador.
class CenterTemplate {
  const CenterTemplate({
    required this.id,
    required this.kind,
    required this.name,
    required this.active,
    required this.libraryUpdate,
    this.current,
    this.draft,
    this.consentValidityMonths,
  });

  /// Más allá de cinco años ya no es un plazo: es no volver a pedirlo.
  static const maxConsentValidityMonths = 60;

  final String id;
  final TemplateKind kind;
  final String name;

  /// Solo en un consentimiento: los meses que vale una vez firmado para un servicio.
  /// `null` si se firma en cada cita.
  final int? consentValidityMonths;

  /// `false` si el centro ha dejado de usarlo.
  final bool active;

  /// La plataforma ha mejorado el documento del que se copió.
  final bool libraryUpdate;

  /// La versión que ve la clienta; `null` mientras no se ha publicado ninguna.
  final TemplateVersion? current;
  final TemplateVersion? draft;

  /// Hay un borrador que dice otra cosa que lo que está en uso.
  bool get pendingChanges =>
      draft != null && draft!.content != current?.content;

  /// De lo que parte quien lo edita.
  TemplateContent get editable =>
      draft?.content ?? current?.content ?? const TemplateContent();

  /// El número que llevará lo próximo que se publique.
  int get nextNumber => draft?.number ?? (current?.number ?? 0) + 1;
}

/// Un documento de la biblioteca de la plataforma, del que se puede partir.
class LibraryText {
  const LibraryText({required this.id, required this.kind, required this.name});

  final String id;
  final TemplateKind kind;
  final String name;
}

/// Los documentos del centro y la biblioteca de la que puede copiar.
class CenterTemplates {
  const CenterTemplates({required this.all, required this.library});

  final List<CenterTemplate> all;
  final List<LibraryText> library;

  CenterTemplate? byId(String id) =>
      all.where((template) => template.id == id).firstOrNull;

  /// Los de una clase: primero los que se usan.
  List<CenterTemplate> of(TemplateKind kind) => [
    for (final active in const [true, false])
      for (final template in all)
        if (template.kind == kind && template.active == active) template,
  ];

  /// De qué se puede partir para añadir uno de esa clase: lo que el centro no ha copiado
  /// ya, porque dos documentos de una clase no pueden llamarse igual.
  List<LibraryText> startingPoints(TemplateKind kind) {
    final taken = {
      for (final template in all)
        if (template.kind == kind) template.name.toLowerCase(),
    };
    return [
      for (final text in library)
        if (text.kind == kind && !taken.contains(text.name.toLowerCase())) text,
    ];
  }
}
