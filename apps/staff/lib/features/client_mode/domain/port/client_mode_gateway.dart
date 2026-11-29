import 'dart:typed_data';

import '../model/client_step.dart';
import '../model/client_visit.dart';
import '../model/guardian.dart';

/// Lo que el modo clienta necesita de fuera. Todas las operaciones lanzan un
/// `ClientModeFailure` si no se pueden completar.
///
/// Si la clienta es menor de edad, cada respuesta lleva a quien la acompaña ([Guardian]) y
/// cada firma, además, la suya.
abstract interface class ClientModeGateway {
  /// Lo que a la clienta de una cita le queda por hacer en la tablet.
  Future<ClientVisit> load({
    required String appointmentId,
    required String clientId,
  });

  /// La clienta acepta o no la política de privacidad. Si no la acepta, el paso sigue
  /// pendiente.
  Future<void> answerPrivacy(
    String appointmentId, {
    required bool accepted,
    Guardian? guardian,
  });

  /// La clienta autoriza o no las fotos de sus sesiones.
  Future<void> answerPhotos(
    String appointmentId, {
    required bool accepted,
    Guardian? guardian,
  });

  /// La clienta acepta o no algo opcional: recibir novedades, que se publique su imagen.
  Future<void> answerOptional(
    String appointmentId,
    OptionalPermission permission, {
    required bool accepted,
    Guardian? guardian,
  });

  /// La clienta confirma que nada ha cambiado en su salud y responde las preguntas de sus
  /// tratamientos de hoy ([treatments], por servicio de la cita). No lleva firma.
  Future<void> confirmQuestionnaire(
    String appointmentId, {
    required Map<String, Map<String, String>> treatments,
  });

  /// La clienta rellena el cuestionario entero y lo firma. Las firmas son imágenes PNG.
  Future<void> submitQuestionnaire(
    String appointmentId, {
    required Map<String, String> answers,
    required Map<String, Map<String, String>> treatments,
    required Uint8List signature,
    Guardian? guardian,
    Uint8List? guardianSignature,
  });

  /// La clienta firma el consentimiento de un servicio. Las firmas son imágenes PNG.
  Future<void> signConsent(
    String appointmentId,
    String lineId, {
    required Uint8List signature,
    Guardian? guardian,
    Uint8List? guardianSignature,
  });
}
