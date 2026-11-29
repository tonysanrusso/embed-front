import 'dart:typed_data';

import '../model/photo_moment.dart';
import '../model/session_note.dart';

/// Lo que queda de la sesión de un servicio en la ficha de la clienta: sus notas, sus fotos
/// y, si se firmó en papel, la foto de su consentimiento. Las operaciones lanzan un
/// `AgendaFailure` si no se pueden completar.
abstract interface class SessionGateway {
  /// La plantilla de notas del servicio y lo que ya haya guardado. Exige permiso clínico.
  Future<SessionNote> note(String appointmentId, String lineId);

  /// Guarda la nota de un servicio ya empezado. Con [complete] se da por terminada; sin
  /// ello queda pendiente y se puede seguir después. [values] va por nombre de campo.
  /// Exige permiso clínico.
  Future<void> saveNote(
    String appointmentId,
    String lineId, {
    required Map<String, String> values,
    required String observations,
    required bool complete,
  });

  /// Añade una foto de la sesión, en JPEG o PNG. Va directa a la ficha de la clienta.
  /// Exige permiso clínico, y que la clienta no haya rechazado las fotos.
  Future<void> addPhoto(
    String appointmentId,
    String lineId, {
    required PhotoMoment moment,
    required Uint8List photo,
  });

  /// Registra el consentimiento de un servicio firmado en papel, con la foto del
  /// documento. Si la clienta es menor de edad hacen falta el nombre y el documento de
  /// quien firma con ella; su firma va en el propio papel.
  Future<void> registerPaperConsent(
    String appointmentId,
    String lineId, {
    required Uint8List photo,
    String? guardianName,
    String? guardianDocument,
  });
}
