import 'package:embed_staff/features/agenda/domain/port/offline_outbox.dart';
import 'package:embed_staff/features/agenda/domain/model/offline_action.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_appointment.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_block.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_changes.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_column.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_day.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_entry.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_entry_state.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_failure.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_room.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_week.dart';
import 'package:embed_staff/features/agenda/domain/model/appointment_service.dart';
import 'package:embed_staff/features/agenda/domain/model/appointment_status.dart';
import 'package:embed_staff/features/agenda/domain/model/branch_moment.dart';
import 'package:embed_staff/features/agenda/domain/model/client_alerts.dart';
import 'package:embed_staff/features/agenda/domain/model/day_opening.dart';
import 'package:embed_staff/features/agenda/domain/model/minute_span.dart';
import 'package:embed_staff/features/agenda/domain/model/professional.dart';
import 'package:embed_staff/features/agenda/domain/model/skip_reason.dart';
import 'package:embed_staff/features/agenda/domain/model/visit_action.dart';
import 'package:embed_staff/features/agenda/domain/model/visit_flow.dart';
import 'package:embed_staff/features/agenda/domain/model/visit_outcome.dart';
import 'package:embed_staff/features/agenda/domain/model/visit_step.dart';
import 'package:embed_staff/features/agenda/domain/port/agenda_gateway.dart';

/// Miércoles 18 de noviembre de 2026.
final wednesday = DateTime.utc(2026, 11, 18);

/// Un servidor de mentira: son las 10:40 del miércoles y la agenda de cada día tiene dos
/// profesionales. Carla tiene a las 10:00 la cita de Ana, que se puede llevar por sus
/// estados; Marta atiende a una clienta de paso.
class FakeAgendaGateway implements AgendaGateway {
  static const anaId = 'cita-ana';

  BranchMoment moment = BranchMoment(day: wednesday, minuteOfDay: 10 * 60 + 40);

  /// Días que se han pedido, en orden.
  final loadedDays = <DateTime>[];

  /// Lo que falla la siguiente carga de un día, si se pone.
  AgendaFailure? failure;

  /// Lo que falla la siguiente consulta de los pasos del día de una profesional, si se pone.
  AgendaFailure? myFlowsFailure;

  /// Lo que falla la siguiente acción sobre una cita, si se pone.
  AgendaFailure? actionFailure;

  /// Otra tablet ha cambiado alguna cita desde la última consulta.
  bool changedElsewhere = false;

  /// Citas que se han añadido desde otra tablet.
  final extraEntries = <AgendaEntry>[];

  /// Cómo está la visita de Ana; `null` si su cita ya no ocupa agenda.
  VisitStatus? anaVisit = VisitStatus.confirmed;

  /// Cómo lleva el pago la cita de Ana.
  PaymentStatus anaPayment = PaymentStatus.unpaid;

  /// La de Ana es una atención sin cita.
  bool anaWalkIn = false;

  /// Al cancelar la clienta, el servidor decide que es fuera de plazo.
  bool cancelsLate = false;

  /// Las horas de antelación que pide el centro para cancelar sin que cuente como falta.
  int lateNoticeHours = 24;

  /// Cómo está el servicio de Ana, y si lleva consentimiento.
  LineStatus anaLine = LineStatus.pending;
  bool anaConsent = false;

  /// El consentimiento de otro día que cubre el servicio de Ana; con él no lo exige.
  ConsentCover? anaCover;

  /// Los servicios de los que se ha pedido firmar de nuevo.
  final consentAskedAgain = <String>[];

  /// Cómo está el segundo servicio de Ana, una manicura con Marta; `null` si solo tiene
  /// el primero.
  LineStatus? anaSecondLine;

  /// Lo que dicen las alertas de la ficha de Ana; `null` si no tiene ninguna.
  List<String>? anaAlerts;

  /// Alguien anota una alerta entre que se comprueba que no hay y se inicia el servicio.
  bool alertsAppearOnStart = false;

  /// El PIN de Carla, con el que inicia sus servicios con consentimiento.
  static const carlaPin = '1234';

  /// Los pasos de la cita de Ana desde que llega.
  List<VisitStep> anaSteps = const [];

  /// El consentimiento del servicio de Ana ya está firmado en esta cita.
  bool anaConsentSigned = false;

  /// Pasos omitidos, con su motivo.
  final skipped = <({String stepId, String? reasonId, String? reasonText})>[];

  /// Los PIN con los que se ha intentado iniciar un servicio, valieran o no.
  final pins = <String?>[];

  /// Lo que se ha hecho con los servicios, en orden.
  final serviceActions =
      <({String lineId, String kind, bool acknowledged, String? reason})>[];

  /// Veces que se ha pedido el contenido de las alertas, que queda como acceso a la ficha.
  int alertContentReads = 0;

  /// Hasta cuándo se le guarda el hueco a Ana mientras espera su adelanto, y los plazos
  /// nuevos que se le han dado.
  DateTime anaDepositDue = DateTime(2026, 11, 19, 10);
  final extended = <({String id, DateTime due})>[];

  /// Los bloqueos de agenda que se han puesto y los que se han quitado.
  final addedBlocks =
      <({String professionalId, int start, int end, String reason})>[];
  final removedBlocks = <String>[];

  /// No hay conexión: nada de lo que va al servidor responde.
  bool offline = false;

  /// Lo que se ha enviado de lo apuntado sin conexión, y qué clase de cosas rechaza el
  /// servidor al recibirlas.
  final synced = <OfflineAction>[];
  Set<OfflineActionKind> rejects = {};

  void _failIfOffline() {
    if (offline) {
      throw const AgendaFailure(AgendaFailureReason.unreachable);
    }
  }

  @override
  Future<List<OfflineOutcome>> syncOffline(List<OfflineAction> actions) async {
    _failIfOffline();
    synced.addAll(actions);
    return [
      for (final action in actions)
        if (rejects.contains(action.kind))
          OfflineOutcome(
            action: action,
            applied: false,
            why: 'La cita ya no está como estaba',
          )
        else
          _apply(action),
    ];
  }

  OfflineOutcome _apply(OfflineAction action) {
    switch (action.kind) {
      case OfflineActionKind.arrived:
        anaVisit = VisitStatus.arrived;
      case OfflineActionKind.lineStarted:
        anaLine = LineStatus.inProgress;
        anaVisit = VisitStatus.inProgress;
      case OfflineActionKind.lineFinished:
        anaLine = LineStatus.completed;
        anaVisit = VisitStatus.completed;
    }
    return OfflineOutcome(action: action, applied: true);
  }

  /// Acciones hechas, con el motivo de cancelación si lo hubo.
  final actions = <({String id, VisitAction action, String? reason})>[];

  int _cursor = 0;

  @override
  Future<BranchMoment> now() async => moment;

  /// Lo que el centro hace el día que se pide; un día corriente si no se dice otra cosa.
  DayOpening opening = const DayOpening(
    kind: DayOpeningKind.open,
    hours: [MinuteSpan(9 * 60, 20 * 60)],
  );

  /// Ese día no hay nadie en turno ni nada en la agenda.
  bool nobody = false;

  /// El centro tiene espacios: una cabina con el servicio de Ana y un sillón bloqueado.
  bool withRooms = false;

  /// Cuántas personas atienden en el centro.
  int attending = 2;

  @override
  Future<int> attendingCount() async {
    _failIfOffline();
    return attending;
  }

  @override
  Future<AgendaDay> loadDay(DateTime day) async {
    final failure = this.failure;
    if (failure != null) {
      this.failure = null;
      throw failure;
    }
    loadedDays.add(day);
    if (nobody) {
      return AgendaDay(
        opening: opening,
        columns: const [],
        appointments: const [],
      );
    }
    final anaVisit = this.anaVisit;
    return AgendaDay(
      opening: opening,
      rooms: [
        if (withRooms) ...[
          AgendaRoom(
            id: 'cabina',
            name: 'Cabina 1',
            color: 0xFF2E86AB,
            entries: [
              if (anaVisit != null)
                AgendaEntry(
                  appointmentId: anaId,
                  lineId: 'linea-ana',
                  span: const MinuteSpan(10 * 60, 11 * 60),
                  serviceName: 'Limpieza facial',
                  clientName: 'Ana Torres',
                  professionalName: 'Carla Rojas',
                  state: AgendaEntryState.of(
                    visit: anaVisit,
                    line: anaLine,
                    payment: anaPayment,
                  ),
                ),
            ],
            blocks: const [],
          ),
          const AgendaRoom(
            id: 'sillon',
            name: 'Sillón',
            entries: [],
            blocks: [
              AgendaBlock(
                id: 'averia',
                span: MinuteSpan(15 * 60, 16 * 60),
                reason: 'Avería',
              ),
            ],
          ),
        ],
      ],
      columns: [
        AgendaColumn(
          professional: const Professional(
            id: 'carla',
            fullName: 'Carla Rojas',
          ),
          shifts: const [MinuteSpan(9 * 60, 18 * 60)],
          entries: [
            if (anaVisit != null)
              AgendaEntry(
                appointmentId: anaId,
                lineId: 'linea-ana',
                span: const MinuteSpan(10 * 60, 11 * 60),
                serviceName: 'Limpieza facial',
                clientName: 'Ana Torres',
                state: AgendaEntryState.of(
                  visit: anaVisit,
                  line: anaLine,
                  payment: anaPayment,
                ),
              ),
            ...extraEntries,
          ],
          blocks: const [],
        ),
        AgendaColumn(
          professional: const Professional(id: 'marta', fullName: 'Marta Díaz'),
          shifts: const [MinuteSpan(9 * 60, 18 * 60)],
          entries: const [
            AgendaEntry(
              appointmentId: 'cita-paso',
              lineId: 'linea-paso',
              span: MinuteSpan(10 * 60 + 30, 11 * 60 + 15),
              serviceName: 'Diseño de cejas',
              state: AgendaEntryState.inProgress,
            ),
          ],
          blocks: [
            if (!removedBlocks.contains('formacion'))
              const AgendaBlock(
                id: 'formacion',
                span: MinuteSpan(12 * 60, 13 * 60),
                reason: 'Formación',
              ),
          ],
        ),
      ],
      appointments: [
        if (anaVisit != null)
          AgendaAppointment(
            id: anaId,
            clientId: 'ana',
            clientName: 'Ana Torres',
            clientPhone: '+51987654321',
            clientTags: const [
              (name: 'Sensible al dolor', color: 0xFF8F2F23),
              (name: 'VIP', color: null),
            ],
            visit: anaVisit,
            payment: anaPayment,
            walkIn: anaWalkIn,
            span: const MinuteSpan(10 * 60, 11 * 60),
            currency: 'PEN',
            // Como en el back: lo que no se realiza sale del importe.
            total:
                (anaLine == LineStatus.notPerformed ? 0 : 90) +
                (anaSecondLine == null ||
                        anaSecondLine == LineStatus.notPerformed
                    ? 0
                    : 40),
            deposit: anaVisit == VisitStatus.pendingDeposit ? 30 : 0,
            depositDue: anaVisit == VisitStatus.pendingDeposit
                ? anaDepositDue
                : null,
            // Su cita es a las 10:00 del día que se mira.
            lateCancelFrom: DateTime(
              day.year,
              day.month,
              day.day,
              10 - lateNoticeHours,
            ),
            lateNoticeHours: lateNoticeHours,
            services: [
              AppointmentService(
                lineId: 'linea-ana',
                serviceId: 'limpieza',
                serviceName: 'Limpieza facial',
                professionalId: 'carla',
                professionalName: 'Carla Rojas',
                startMinute: 10 * 60,
                price: 90,
                status: anaLine,
                requiresConsent: anaConsent && anaCover == null,
                consentCover: anaCover,
              ),
              if (anaSecondLine case final second?)
                AppointmentService(
                  lineId: 'linea-ana-2',
                  serviceId: 'manicura',
                  serviceName: 'Manicura',
                  professionalId: 'marta',
                  professionalName: 'Marta Díaz',
                  startMinute: 11 * 60,
                  price: 40,
                  status: second,
                  requiresConsent: false,
                ),
            ],
          ),
        AgendaAppointment(
          id: 'cita-paso',
          visit: VisitStatus.inProgress,
          payment: PaymentStatus.unpaid,
          span: const MinuteSpan(10 * 60 + 30, 11 * 60 + 15),
          currency: 'PEN',
          total: 40,
          deposit: 0,
          // Una atención sin cita: nadie la reservó con antelación.
          lateCancelFrom: DateTime(day.year, day.month, day.day, 10, 30),
          lateNoticeHours: lateNoticeHours,
          services: const [
            AppointmentService(
              lineId: 'linea-paso',
              serviceId: 'cejas',
              serviceName: 'Diseño de cejas',
              professionalId: 'marta',
              professionalName: 'Marta Díaz',
              startMinute: 10 * 60 + 30,
              price: 40,
              status: LineStatus.inProgress,
              requiresConsent: false,
            ),
          ],
        ),
      ],
    );
  }

  /// Los lunes de las semanas que se han pedido, en orden.
  final loadedWeeks = <DateTime>[];

  /// Lo que falla la siguiente carga de una semana, si se pone.
  AgendaFailure? weekFailure;

  /// Los días en los que Carla no tiene turno, del 1 (lunes) al 7 (domingo).
  Set<int> carlaDaysOff = const {DateTime.sunday};

  /// La semana: la cita de Ana es del miércoles 18, y la de Marta, de cada día. Los
  /// demás días tienen sus turnos y nada más.
  @override
  Future<AgendaWeek> loadWeek(DateTime monday) async {
    final failure = weekFailure;
    if (failure != null) {
      weekFailure = null;
      throw failure;
    }
    loadedWeeks.add(monday);
    final days = <AgendaDay>[];
    for (var index = 0; index < AgendaWeek.length; index++) {
      final date = DateTime.utc(monday.year, monday.month, monday.day + index);
      final day = await loadDay(date);
      loadedDays.removeLast();
      final ana = date == wednesday;
      days.add(
        AgendaDay(
          opening: date.weekday == DateTime.sunday
              ? const DayOpening(kind: DayOpeningKind.closed, hours: [])
              : day.opening,
          appointments: [
            for (final appointment in day.appointments)
              if (ana || appointment.id != anaId) appointment,
          ],
          columns: [
            for (final column in day.columns)
              if (column.professional.id != 'carla')
                column
              else if (!carlaDaysOff.contains(date.weekday))
                AgendaColumn(
                  professional: column.professional,
                  shifts: column.shifts,
                  blocks: column.blocks,
                  entries: [
                    for (final entry in column.entries)
                      if (ana || entry.appointmentId != anaId) entry,
                  ],
                ),
          ],
        ),
      );
    }
    return AgendaWeek(monday: monday, days: days);
  }

  /// Citas cuyos datos de la clienta se han dado por completos.
  final registrationsCompleted = <String>[];

  @override
  Future<void> completeRegistration(String appointmentId) async {
    registrationsCompleted.add(appointmentId);
    anaSteps = [
      for (final step in anaSteps)
        if (step.kind == VisitStepKind.registrationData)
          VisitStep(
            id: step.id,
            kind: step.kind,
            actor: step.actor,
            status: VisitStepStatus.done,
          )
        else
          step,
    ];
  }

  /// Los pasos solo existen desde que la clienta llega, y solo trae los de quien pregunta:
  /// aquí, siempre los de Carla.
  @override
  Future<Map<String, VisitFlow>> myFlows(DateTime day) async {
    final failure = myFlowsFailure;
    if (failure != null) {
      myFlowsFailure = null;
      throw failure;
    }
    return {
      if (anaVisit != null && anaSteps.isNotEmpty) anaId: await flow(anaId),
    };
  }

  @override
  Future<AgendaChanges> changesSince(String? cursor) async {
    _failIfOffline();
    final changed = cursor != null && changedElsewhere;
    changedElsewhere = false;
    return AgendaChanges(cursor: 'cursor-${++_cursor}', changed: changed);
  }

  @override
  Future<VisitOutcome> act(
    String appointmentId,
    VisitAction action, {
    String? reason,
  }) async {
    _failIfOffline();
    final failure = actionFailure;
    if (failure != null) {
      actionFailure = null;
      throw failure;
    }
    actions.add((id: appointmentId, action: action, reason: reason));
    anaVisit = switch (action) {
      VisitAction.confirm => VisitStatus.confirmed,
      VisitAction.unconfirm => VisitStatus.booked,
      VisitAction.arrive => VisitStatus.arrived,
      // Ana estaba confirmada antes de llegar.
      VisitAction.undoArrival => VisitStatus.confirmed,
      // Lo que ya no se va a hacer deja de ocupar agenda.
      VisitAction.noShow ||
      VisitAction.cancelByClient ||
      VisitAction.cancelByCenter ||
      VisitAction.leaveUnserved => null,
    };
    return switch (action) {
      VisitAction.cancelByClient =>
        cancelsLate ? VisitOutcome.cancelledLate : VisitOutcome.cancelledOnTime,
      VisitAction.cancelByCenter => VisitOutcome.cancelledByCenter,
      VisitAction.noShow => VisitOutcome.noShow,
      VisitAction.leaveUnserved => VisitOutcome.notPerformed,
      VisitAction.confirm ||
      VisitAction.unconfirm ||
      VisitAction.arrive ||
      VisitAction.undoArrival => VisitOutcome.done,
    };
  }

  @override
  Future<ClientAlerts?> clientAlerts(
    String clientId, {
    required bool withContent,
  }) async {
    _failIfAsked();
    final alerts = anaAlerts;
    if (alerts == null) {
      return null;
    }
    if (withContent) {
      alertContentReads++;
    }
    return ClientAlerts(descriptions: withContent ? alerts : const []);
  }

  @override
  Future<void> startService(
    String appointmentId,
    String lineId, {
    required bool alertsAcknowledged,
    String? pin,
  }) async {
    _failIfAsked();
    // Como en el servidor: con consentimiento, solo con el PIN de su profesional. Si lo
    // cubre uno vigente de otro día, se inicia como uno sin consentimiento.
    if (anaConsent && anaCover == null) {
      pins.add(pin);
      if (pin != carlaPin) {
        throw const AgendaFailure(AgendaFailureReason.wrongPin);
      }
    }
    // Sin el cuestionario de salud respondido u omitido, tampoco.
    if (lineId == 'linea-ana' && _anaQuestionnaireMissing) {
      throw const AgendaFailure(AgendaFailureReason.outdated);
    }
    // Y con alertas, sin confirmación no empieza.
    if ((anaAlerts != null || alertsAppearOnStart) && !alertsAcknowledged) {
      throw const AgendaFailure(AgendaFailureReason.alertsPending);
    }
    serviceActions.add((
      lineId: lineId,
      kind: 'start',
      acknowledged: alertsAcknowledged,
      reason: null,
    ));
    anaLine = LineStatus.inProgress;
    anaVisit = VisitStatus.inProgress;
  }

  @override
  Future<void> finishService(String appointmentId, String lineId) async {
    _failIfAsked();
    serviceActions.add((
      lineId: lineId,
      kind: 'finish',
      acknowledged: false,
      reason: null,
    ));
    anaLine = LineStatus.completed;
    anaVisit = VisitStatus.completed;
  }

  @override
  Future<VisitOutcome> dropService(
    String appointmentId,
    String lineId,
    String reason,
  ) async {
    _failIfAsked();
    serviceActions.add((
      lineId: lineId,
      kind: 'drop',
      acknowledged: false,
      reason: reason,
    ));
    if (lineId == 'linea-ana') {
      anaLine = LineStatus.notPerformed;
    } else {
      anaSecondLine = LineStatus.notPerformed;
    }
    final lines = [anaLine, ?anaSecondLine];
    // Como en el servidor: si aún queda algo por hacer, la visita sigue; si algo se hizo,
    // acaba; y si no se ha hecho nada, queda como no realizada y deja de ocupar agenda.
    if (lines.any(
      (line) => line == LineStatus.pending || line == LineStatus.inProgress,
    )) {
      return VisitOutcome.done;
    }
    if (lines.contains(LineStatus.completed)) {
      anaVisit = VisitStatus.completed;
      return VisitOutcome.done;
    }
    anaVisit = null;
    return VisitOutcome.notPerformed;
  }

  @override
  Future<void> extendDeposit(String appointmentId, DateTime due) async {
    _failIfAsked();
    extended.add((id: appointmentId, due: due));
    anaDepositDue = due;
  }

  @override
  Future<void> addBlock({
    required String professionalId,
    required DateTime day,
    required int startMinute,
    required int endMinute,
    required String reason,
  }) async {
    _failIfAsked();
    addedBlocks.add((
      professionalId: professionalId,
      start: startMinute,
      end: endMinute,
      reason: reason,
    ));
  }

  @override
  Future<void> removeBlock(String blockId) async {
    _failIfAsked();
    removedBlocks.add(blockId);
  }

  /// El servicio de Ana pide el cuestionario de salud: como en el servidor, mientras siga
  /// pendiente no se inicia.
  bool get _anaQuestionnaireMissing => anaSteps.any(
    (step) => step.kind == VisitStepKind.healthQuestionnaire && step.pending,
  );

  @override
  Future<VisitFlow> flow(String appointmentId) async => VisitFlow(
    steps: appointmentId == anaId ? anaSteps : const [],
    consentSigned: {
      if (!anaConsent || anaConsentSigned) 'linea-ana',
      'linea-paso',
    },
    questionnaireMissing: {
      if (appointmentId == anaId && _anaQuestionnaireMissing) 'linea-ana',
    },
  );

  @override
  Future<List<SkipReason>> skipReasons(VisitStepKind kind) async => [
    if (kind == VisitStepKind.photoAuthorization)
      const SkipReason(
        id: 'no-quiso',
        description: 'La clienta no quiso fotos',
      ),
  ];

  @override
  Future<void> requestConsentAgain(String appointmentId, String lineId) async {
    _failIfAsked();
    consentAskedAgain.add(lineId);
    // Como el servidor: deja de estar cubierto, lo exige y nace su paso, pendiente.
    anaCover = null;
    anaConsent = true;
    anaSteps = [
      ...anaSteps,
      const VisitStep(
        id: 'paso-consentimiento',
        lineId: 'linea-ana',
        kind: VisitStepKind.consent,
        actor: VisitStepActor.client,
        status: VisitStepStatus.pending,
      ),
    ];
  }

  @override
  Future<void> skipStep(
    String appointmentId,
    String stepId, {
    String? reasonId,
    String? reasonText,
  }) async {
    _failIfAsked();
    skipped.add((stepId: stepId, reasonId: reasonId, reasonText: reasonText));
    anaSteps = [
      for (final step in anaSteps)
        step.id == stepId
            ? VisitStep(
                id: step.id,
                lineId: step.lineId,
                kind: step.kind,
                actor: step.actor,
                status: VisitStepStatus.skipped,
              )
            : step,
    ];
  }

  void _failIfAsked() {
    _failIfOffline();
    final failure = actionFailure;
    if (failure != null) {
      actionFailure = null;
      throw failure;
    }
  }
}

/// Lo apuntado sin conexión, en memoria.
class FakeOfflineOutbox implements OfflineOutbox {
  List<OfflineAction> stored = [];

  @override
  Future<List<OfflineAction>> read() async => stored;

  @override
  Future<void> write(List<OfflineAction> actions) async => stored = actions;
}
