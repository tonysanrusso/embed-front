import '../model/center_templates.dart';

/// Los documentos que la clienta acepta, firma o responde. Las operaciones lanzan
/// `SettingsFailure`.
abstract interface class DocumentsGateway {
  Future<CenterTemplates> templates();

  /// Copia un documento de la biblioteca. Nace como borrador, sin publicar, y devuelve su
  /// identificador.
  Future<String> copy(String libraryId);

  /// Crea uno propio, también como borrador, y devuelve su identificador.
  Future<String> create(
    TemplateKind kind,
    String name,
    TemplateContent content,
  );

  /// Guarda el borrador. La versión en uso no cambia.
  Future<void> saveDraft(String id, TemplateContent content);

  /// El borrador pasa a ser la versión en uso. Quien publica confirma que el texto lo ha
  /// validado el responsable sanitario o legal del centro, y queda apuntado.
  Future<void> publish(String id);

  /// Le cambia el nombre, o deja de usarlo o lo recupera.
  Future<void> update(String id, {required String name, required bool active});

  /// Dice cada cuánto se firma un consentimiento: [months] meses que vale una vez firmado,
  /// o `null` para firmarlo en cada cita.
  Future<void> setConsentValidity(String id, int? months);

  /// Borra uno que nunca se ha publicado: nadie lo ha visto. Uno publicado no se borra.
  Future<void> discard(String id);

  /// Tira el borrador de uno ya publicado: lo que está en uso sigue como estaba.
  Future<void> discardDraft(String id);

  /// Trae como borrador lo nuevo de la biblioteca, y lo devuelve.
  Future<TemplateContent> adoptLibraryUpdate(String id);
}
