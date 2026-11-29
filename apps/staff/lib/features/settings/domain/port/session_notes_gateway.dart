import '../model/session_notes.dart';

/// Las plantillas de notas de sesión. Las operaciones lanzan `SettingsFailure`.
abstract interface class SessionNotesGateway {
  /// Todas, las que se usan y las que no, por nombre.
  Future<List<NoteTemplate>> templates();

  /// Crea una y devuelve su identificador.
  Future<String> create(NoteTemplateData data);

  /// Sustituye su nombre y sus campos, y la deja en uso o no. Las notas ya escritas no
  /// cambian: guardan sus propias etiquetas.
  Future<void> update(String id, NoteTemplateData data, {required bool active});
}
