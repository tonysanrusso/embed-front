import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/center_templates.dart';
import 'settings_ports.dart';

// No se descarta al dejar de mirarlo: guardar lleva su tiempo y, al acabar, todavía tiene
// que poner al día lo que se ve.
final documentsEditorProvider = Provider<DocumentsEditor>(DocumentsEditor.new);

/// Cambia los documentos del centro. Las operaciones lanzan `SettingsFailure`.
class DocumentsEditor {
  const DocumentsEditor(this._ref);

  final Ref _ref;

  /// Copia un texto de la biblioteca y devuelve el identificador del documento nuevo.
  Future<String> copy(String libraryId) async {
    final id = await _ref.read(documentsGatewayProvider).copy(libraryId);
    _ref.invalidate(centerTemplatesProvider);
    return id;
  }

  /// Crea un documento propio, como borrador, y devuelve su identificador.
  Future<String> create(
    TemplateKind kind,
    String name,
    TemplateContent content,
  ) async {
    final id = await _ref
        .read(documentsGatewayProvider)
        .create(kind, name, content);
    _ref.invalidate(centerTemplatesProvider);
    return id;
  }

  Future<void> saveDraft(String id, TemplateContent content) async {
    await _ref.read(documentsGatewayProvider).saveDraft(id, content);
    _ref.invalidate(centerTemplatesProvider);
  }

  /// Publica lo que se está viendo: si no es lo que hay guardado en el borrador, lo guarda
  /// antes.
  Future<void> publish(CenterTemplate template, TemplateContent content) async {
    final gateway = _ref.read(documentsGatewayProvider);
    if (template.draft?.content != content) {
      await gateway.saveDraft(template.id, content);
    }
    await gateway.publish(template.id);
    _ref.invalidate(centerTemplatesProvider);
  }

  Future<void> rename(CenterTemplate template, String name) =>
      _update(template, name: name, active: template.active);

  /// Deja de usarlo, o lo recupera. No borra nada: lo firmado se conserva.
  Future<void> setActive(CenterTemplate template, {required bool active}) =>
      _update(template, name: template.name, active: active);

  /// Dice cada cuánto se firma un consentimiento: en cada cita (`null`) o una vez, valiendo
  /// esos meses. Vale desde la siguiente llegada.
  Future<void> setConsentValidity(CenterTemplate template, int? months) async {
    await _ref
        .read(documentsGatewayProvider)
        .setConsentValidity(template.id, months);
    _ref.invalidate(centerTemplatesProvider);
  }

  /// Borra uno que nunca se ha publicado. Si venía de la biblioteca, vuelve a estar ahí.
  Future<void> discard(CenterTemplate template) async {
    await _ref.read(documentsGatewayProvider).discard(template.id);
    _ref.invalidate(centerTemplatesProvider);
  }

  /// Tira los cambios guardados de uno ya publicado: sigue en uso lo que estaba.
  Future<void> discardDraft(CenterTemplate template) async {
    await _ref.read(documentsGatewayProvider).discardDraft(template.id);
    _ref.invalidate(centerTemplatesProvider);
  }

  /// Trae como borrador lo nuevo de la biblioteca, y lo devuelve.
  Future<TemplateContent> adoptLibraryUpdate(String id) async {
    final body = await _ref
        .read(documentsGatewayProvider)
        .adoptLibraryUpdate(id);
    _ref.invalidate(centerTemplatesProvider);
    return body;
  }

  Future<void> _update(
    CenterTemplate template, {
    required String name,
    required bool active,
  }) async {
    await _ref
        .read(documentsGatewayProvider)
        .update(template.id, name: name, active: active);
    _ref.invalidate(centerTemplatesProvider);
  }
}
