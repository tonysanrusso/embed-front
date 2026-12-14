import '../model/offline_action.dart';
import '../model/agenda_changes.dart';
import '../model/agenda_day.dart';
import '../model/agenda_week.dart';
import '../model/branch_moment.dart';
import '../model/client_alerts.dart';
import '../model/skip_reason.dart';
import '../model/visit_flow.dart';
import '../model/visit_step.dart';
import '../model/visit_action.dart';
import '../model/visit_outcome.dart';

/// Lo que la agenda necesita del servidor. Las operaciones lanzan `AgendaFailure`.
abstract interface class AgendaGateway {
  /// Qué día y qué hora es ahora en la sede.
  Future<BranchMoment> now();

  /// Cuántas personas atienden en el centro. Si es una sola, su día es el del centro.
  Future<int> attendingCount();

  /// La agenda de un día, por profesional, en la hora de la sede.
  Future<AgendaDay> loadDay(DateTime day);

  /// La agenda de la semana que empieza ese lunes, día a día, en la hora de la sede.
  Future<AgendaWeek> loadWeek(DateTime monday);

  /// Pregunta si ha cambiado alguna cita desde [cursor]; sin él, solo devuelve desde
  /// dónde seguir preguntando.
  Future<AgendaChanges> changesSince(String? cursor);

  /// Lleva la visita de una cita a su siguiente punto y dice cómo ha quedado.
  ///
  /// [reason] es por qué no se va a hacer: opcional si la cancela la clienta, obligado si
  /// la cancela el centro o si se va sin que se le haga nada.
  Future<VisitOutcome> act(
    String appointmentId,
    VisitAction action, {
    String? reason,
  });

  /// Las alertas activas de una clienta; `null` si no tiene ninguna. Con [withContent] trae
  /// lo que dicen, que solo puede pedir quien tiene permiso clínico y queda registrado
  /// como acceso a su ficha.
  Future<ClientAlerts?> clientAlerts(
    String clientId, {
    required bool withContent,
  });

  /// Empieza un servicio. Si la clienta tiene alertas, [alertsAcknowledged] dice que quien
  /// lo inicia las ha tenido en cuenta; sin ello el servidor no lo deja empezar. Un
  /// servicio con consentimiento lo inicia su profesional con su [pin], que equivale a su
  /// firma en el documento.
  Future<void> startService(
    String appointmentId,
    String lineId, {
    required bool alertsAcknowledged,
    String? pin,
  });

  /// Los pasos del flujo de una cita cuya clienta ya ha llegado.
  Future<VisitFlow> flow(String appointmentId);

  /// Los pasos de las citas de [day] en las que trabaja quien tiene la sesión, por cita.
  Future<Map<String, VisitFlow>> myFlows(DateTime day);

  /// Da por completos los datos de la clienta de una cita: su ficha ya tiene el documento
  /// y la fecha de nacimiento que sus servicios exigen.
  Future<void> completeRegistration(String appointmentId);

  /// Los motivos que el centro ofrece para omitir un paso de ese tipo.
  Future<List<SkipReason>> skipReasons(VisitStepKind kind);

  /// Omite un paso, con un motivo de la lista ([reasonId]) o uno escrito ([reasonText]).
  Future<void> skipStep(
    String appointmentId,
    String stepId, {
    String? reasonId,
    String? reasonText,
  });

  /// Pide firmar de nuevo el consentimiento de un servicio que lo tenía vigente de otro día.
  Future<void> requestConsentAgain(String appointmentId, String lineId);

  Future<void> finishService(String appointmentId, String lineId);

  /// El servicio no se realiza: sale del importe de la cita y deja libre su hueco. Si era
  /// lo único que quedaba y no se ha hecho nada, la visita entera queda como no realizada.
  Future<VisitOutcome> dropService(
    String appointmentId,
    String lineId,
    String reason,
  );

  /// Guarda el hueco de una cita que espera su adelanto hasta [due], en el reloj de la
  /// sede.
  Future<void> extendDeposit(String appointmentId, DateTime due);

  /// Bloquea la agenda de una profesional ese día, entre esos minutos desde la
  /// medianoche de la sede, con su motivo. No mueve ni cancela las citas que ya tenga.
  Future<void> addBlock({
    required String professionalId,
    required DateTime day,
    required int startMinute,
    required int endMinute,
    required String reason,
  });

  /// Quita un bloqueo de agenda.
  Future<void> removeBlock(String blockId);

  /// Envía lo que se apuntó sin conexión, en el orden en que ocurrió, y devuelve qué pasó
  /// con cada cosa. Una que no puede aplicarse no impide las demás.
  Future<List<OfflineOutcome>> syncOffline(List<OfflineAction> actions);
}
