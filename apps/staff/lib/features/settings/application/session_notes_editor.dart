import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/session_notes.dart';
import 'settings_ports.dart';

// No se descarta al dejar de mirarlo: guardar lleva su tiempo y, al acabar, todavía tiene
// que poner al día lo que se ve.
final sessionNotesEditorProvider = Provider<SessionNotesEditor>(
  SessionNotesEditor.new,
);

/// Cambia las plantillas de notas de sesión. Las operaciones lanzan `SettingsFailure`.
class SessionNotesEditor {
  const SessionNotesEditor(this._ref);

  final Ref _ref;

  /// Crea una plantilla y devuelve su identificador.
  Future<String> create(NoteTemplateData data) async {
    final id = await _ref.read(sessionNotesGatewayProvider).create(data);
    _ref.invalidate(noteTemplatesProvider);
    return id;
  }

  /// Cambia su nombre y sus campos; sigue en uso o no, como estuviera.
  Future<void> save(NoteTemplate template, NoteTemplateData data) =>
      _update(template.id, data, active: template.active);

  /// Deja de usarla, o la recupera, tal como está guardada.
  Future<void> setActive(NoteTemplate template, {required bool active}) =>
      _update(template.id, template.data, active: active);

  Future<void> _update(
    String id,
    NoteTemplateData data, {
    required bool active,
  }) async {
    await _ref
        .read(sessionNotesGatewayProvider)
        .update(id, data, active: active);
    _ref.invalidate(noteTemplatesProvider);
  }
}
