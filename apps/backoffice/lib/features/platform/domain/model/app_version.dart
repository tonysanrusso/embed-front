/// Dónde corre la app del personal.
enum AppKind { tablet, web }

/// La versión mínima de la app que la plataforma admite en un sitio. Una app por debajo de
/// ella no deja hacer nada hasta que se actualiza.
class AppVersion {
  const AppVersion({required this.kind, required this.minimum});

  static final _semantic = RegExp(r'^\d{1,4}\.\d{1,4}\.\d{1,4}$');

  final AppKind kind;

  /// Versión semántica: `1.4.0`.
  final String minimum;

  /// Lo escrito es una versión: tres números separados por puntos.
  static bool valid(String text) => _semantic.hasMatch(text.trim());
}
