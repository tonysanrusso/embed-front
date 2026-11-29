import 'package:embed_shared/templates/template_content.dart';

/// Un texto base: un documento de la biblioteca de la plataforma, del que parten los
/// centros, con su última versión publicada.
class BaseText {
  const BaseText({
    required this.id,
    required this.kind,
    required this.name,
    required this.active,
    required this.version,
    required this.content,
    required this.publishedOn,
  });

  final String id;
  final TemplateKind kind;
  final String name;

  /// Se ofrece. Retirado deja de ofrecerse; las copias de los centros no cambian.
  final bool active;

  /// El número de la versión publicada, lo que dice y cuándo se publicó, en la hora de
  /// quien mira el panel.
  final int version;
  final TemplateContent content;
  final DateTime publishedOn;
}
