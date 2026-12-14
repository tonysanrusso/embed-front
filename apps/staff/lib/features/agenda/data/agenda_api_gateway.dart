import 'package:embed_api/embed_api.dart' as dto;

import '../../../core/api/api_client.dart';

import 'package:embed_shared/api/api_failure.dart';

import '../../../core/api/branch_directory.dart';
import '../domain/model/offline_action.dart';
import '../domain/model/agenda_changes.dart';
import '../domain/model/agenda_day.dart';
import '../domain/model/agenda_failure.dart';
import '../domain/model/agenda_week.dart';
import '../domain/model/branch_moment.dart';
import '../domain/model/client_alerts.dart';
import '../domain/model/skip_reason.dart';
import '../domain/model/visit_flow.dart';
import '../domain/model/visit_step.dart';
import '../domain/model/visit_action.dart';
import '../domain/model/visit_outcome.dart';
import '../domain/port/agenda_gateway.dart';
import 'agenda_day_assembler.dart';

/// La agenda contra la API de la app.
///
/// La vista del día se compone de varias consultas a la vez: las citas y el cuadrante solo
/// traen identificadores, y los nombres salen del directorio de profesionales y del
/// catálogo.
class AgendaApiGateway implements AgendaGateway {
  const AgendaApiGateway(this._client, this._branches);

  // Códigos de error del back (tabla de app-api.yaml) que la agenda distingue: la cita ya
  // no existe, su estado ya no admite la acción, su consentimiento no está firmado como
  // se veía o sus datos ya no están como se veían (siguen incompletos, o el paso ya no
  // está pendiente); las alertas sin confirmar; el PIN de quien inicia, y el centro
  // suspendido.
  static const _reasons = {
    'ERR-APT-404': AgendaFailureReason.outdated,
    'ERR-APT-4043': AgendaFailureReason.outdated,
    'ERR-APT-4223': AgendaFailureReason.outdated,
    'ERR-APT-4229': AgendaFailureReason.outdated,
    // La app no deja iniciar sin el cuestionario: si el servidor lo rechaza es que la cita
    // ha cambiado en otra tablet.
    'ERR-APT-4237': AgendaFailureReason.outdated,
    'ERR-APT-4233': AgendaFailureReason.outdated,
    'ERR-APT-4234': AgendaFailureReason.outdated,
    'ERR-CLN-4230': AgendaFailureReason.alertsPending,
    'ERR-STF-4032': AgendaFailureReason.wrongPin,
    'ERR-STF-4031': AgendaFailureReason.pinLocked,
    'ERR-CTR-4031': AgendaFailureReason.centerSuspended,
  };

  final ApiClient _client;
  final BranchDirectory _branches;

  @override
  Future<BranchMoment> now() => _guarded(() async {
    final now = (await _branches.main()).now();
    return BranchMoment(
      day: DateTime.utc(now.year, now.month, now.day),
      minuteOfDay: now.hour * 60 + now.minute,
    );
  });

  @override
  Future<int> attendingCount() => _guarded(
    () async => (await _client.send(
      (api) => api.getAppEmployeesApi().listProfessionals(),
    )).length,
  );

  @override
  Future<AgendaDay> loadDay(DateTime day) => _guarded(() async {
    final branch = await _branches.main();
    final date = Branch.dateText(day);
    final assembler = AgendaDayAssembler(day: day, location: branch.location);
    // En paralelo; si una falla, la primera en fallar decide el error.
    final results = await Future.wait<Object>([
      _client.send((api) => api.getAppEmployeesApi().listProfessionals()),
      _client.send(
        (api) => api.getAppSchedulesApi().getWorkSchedule(from: date, to: date),
      ),
      _client.send((api) => api.getAppCatalogApi().listServices()),
      _client.send(
        (api) =>
            api.getAppAppointmentsApi().listAppointments(from: date, to: date),
      ),
      _client.send(
        (api) => api.getAppAgendaApi().listEmployeeBlocks(from: date, to: date),
      ),
      _client.send(
        (api) => api.getAppBranchesApi().getBranchCalendar(
          id: branch.id,
          from: date,
          to: date,
        ),
      ),
      _client.send(
        (api) => api.getAppFlowApi().listAwaitingConsent(date: date),
      ),
      // Para la vista por espacio: los espacios y cuándo están bloqueados.
      _client.send((api) => api.getAppResourcesApi().listRooms()),
      _client.send(
        (api) => api.getAppResourcesApi().listResourceBlocks(
          from: assembler.from,
          to: assembler.to,
        ),
      ),
    ], eagerError: true);

    return assembler.assemble(
      professionals: results[0] as List<dto.ProfessionalResponse>,
      workDays: results[1] as List<dto.WorkDayResponse>,
      services: results[2] as List<dto.ServiceSummaryResponse>,
      appointments: results[3] as List<dto.AppointmentResponse>,
      blocks: results[4] as List<dto.EmployeeBlockResponse>,
      branchDay: (results[5] as List<dto.BranchDayResponse>).single,
      awaitingConsent: (results[6] as dto.AwaitingConsentResponse).lineIds
          .toSet(),
      rooms: results[7] as List<dto.RoomResponse>,
      roomBlocks: results[8] as List<dto.ResourceBlockResponse>,
    );
  });

  /// La semana se trae de una vez: las mismas consultas que un día, pero de lunes a
  /// domingo. Siete veces las de un día serían medio centenar de peticiones.
  @override
  Future<AgendaWeek> loadWeek(DateTime monday) => _guarded(() async {
    final branch = await _branches.main();
    final from = Branch.dateText(monday);
    final to = Branch.dateText(
      DateTime.utc(
        monday.year,
        monday.month,
        monday.day + AgendaWeek.length - 1,
      ),
    );
    // Solo quien ya ha llegado puede tener un consentimiento por firmar: es cosa de hoy.
    final now = branch.now();
    final today = Branch.dateText(DateTime.utc(now.year, now.month, now.day));
    final todayInWeek = today.compareTo(from) >= 0 && today.compareTo(to) <= 0;
    final results = await Future.wait<Object>([
      _client.send((api) => api.getAppEmployeesApi().listProfessionals()),
      _client.send(
        (api) => api.getAppSchedulesApi().getWorkSchedule(from: from, to: to),
      ),
      _client.send((api) => api.getAppCatalogApi().listServices()),
      _client.send(
        (api) =>
            api.getAppAppointmentsApi().listAppointments(from: from, to: to),
      ),
      _client.send(
        (api) => api.getAppAgendaApi().listEmployeeBlocks(from: from, to: to),
      ),
      _client.send(
        (api) => api.getAppBranchesApi().getBranchCalendar(
          id: branch.id,
          from: from,
          to: to,
        ),
      ),
      if (todayInWeek)
        _client.send(
          (api) => api.getAppFlowApi().listAwaitingConsent(date: today),
        ),
    ], eagerError: true);

    return AgendaWeekAssembler(
      monday: monday,
      location: branch.location,
    ).assemble(
      professionals: results[0] as List<dto.ProfessionalResponse>,
      workDays: results[1] as List<dto.WorkDayResponse>,
      services: results[2] as List<dto.ServiceSummaryResponse>,
      appointments: results[3] as List<dto.AppointmentResponse>,
      blocks: results[4] as List<dto.EmployeeBlockResponse>,
      branchDays: results[5] as List<dto.BranchDayResponse>,
      awaitingConsent: todayInWeek
          ? (results[6] as dto.AwaitingConsentResponse).lineIds.toSet()
          : const {},
    );
  });

  @override
  Future<AgendaChanges> changesSince(String? cursor) => _guarded(() async {
    final changes = await _client.send(
      (api) => api.getAppAgendaApi().getAgendaChanges(
        since: cursor == null ? null : DateTime.parse(cursor),
      ),
    );
    return AgendaChanges(
      cursor: changes.cursor.toUtc().toIso8601String(),
      // Sin cursor, la respuesta trae lo de las últimas horas: no es un cambio.
      changed: cursor != null && changes.appointmentIds.isNotEmpty,
    );
  });

  @override
  Future<VisitOutcome> act(
    String appointmentId,
    VisitAction action, {
    String? reason,
  }) => _guarded(() async {
    final changed = await _client.send((api) {
      final appointments = api.getAppAppointmentsApi();
      return switch (action) {
        VisitAction.confirm => appointments.confirmAppointment(
          id: appointmentId,
        ),
        VisitAction.unconfirm => appointments.unconfirmAppointment(
          id: appointmentId,
        ),
        VisitAction.arrive => appointments.markAppointmentArrived(
          id: appointmentId,
        ),
        VisitAction.undoArrival => appointments.undoAppointmentArrival(
          id: appointmentId,
        ),
        VisitAction.noShow => appointments.markAppointmentNoShow(
          id: appointmentId,
        ),
        VisitAction.cancelByClient => appointments.cancelAppointment(
          id: appointmentId,
          appointmentCancellationRequest: dto.AppointmentCancellationRequest(
            cause: dto.AppointmentCancellationCause.CLIENT,
            reason: reason,
          ),
        ),
        VisitAction.cancelByCenter => appointments.cancelAppointment(
          id: appointmentId,
          appointmentCancellationRequest: dto.AppointmentCancellationRequest(
            cause: dto.AppointmentCancellationCause.CENTER,
            reason: reason,
          ),
        ),
        VisitAction.leaveUnserved => appointments.markAppointmentNotPerformed(
          id: appointmentId,
          // Sin motivo el servidor no lo admite: el panel no deja llegar hasta aquí.
          appointmentNotPerformedRequest: dto.AppointmentNotPerformedRequest(
            reason: reason ?? '',
          ),
        ),
      };
    });
    return _outcome(changed);
  });

  /// Cómo ha quedado la cita, por lo que el servidor devuelve de ella.
  static VisitOutcome _outcome(dto.AppointmentResponse appointment) =>
      switch (appointment.visitStatus) {
        dto.VisitStatus.CANCELLED_LATE => VisitOutcome.cancelledLate,
        dto.VisitStatus.CANCELLED_ON_TIME =>
          appointment.cancellationCause ==
                  dto.AppointmentCancellationCause.CENTER
              ? VisitOutcome.cancelledByCenter
              : VisitOutcome.cancelledOnTime,
        dto.VisitStatus.NO_SHOW => VisitOutcome.noShow,
        dto.VisitStatus.NOT_PERFORMED => VisitOutcome.notPerformed,
        _ => VisitOutcome.done,
      };

  @override
  Future<ClientAlerts?> clientAlerts(
    String clientId, {
    required bool withContent,
  }) => _guarded(() async {
    final summary = await _client.send(
      (api) => api.getAppClinicalApi().getClinicalSummary(id: clientId),
    );
    if (!summary.hasAlerts) {
      return null;
    }
    if (!withContent) {
      return const ClientAlerts(descriptions: []);
    }
    final record = await _client.send(
      (api) => api.getAppClinicalApi().getClinicalRecord(id: clientId),
    );
    return ClientAlerts(
      descriptions: [
        for (final alert in record.alerts)
          if (alert.active) alert.description,
      ],
    );
  });

  @override
  Future<void> startService(
    String appointmentId,
    String lineId, {
    required bool alertsAcknowledged,
    String? pin,
  }) => _guarded(() async {
    await _client.send(
      (api) => api.getAppAppointmentsApi().startAppointmentLine(
        id: appointmentId,
        lineId: lineId,
        lineStartRequest: dto.LineStartRequest(
          alertsAcknowledged: alertsAcknowledged,
          pin: pin,
        ),
      ),
    );
  });

  @override
  Future<VisitFlow> flow(String appointmentId) => _guarded(() async {
    final flow = await _client.send(
      (api) => api.getAppFlowApi().getAppointmentFlow(id: appointmentId),
    );
    return _flow(flow);
  });

  @override
  Future<Map<String, VisitFlow>> myFlows(DateTime day) => _guarded(() async {
    final flows = await _client.send(
      (api) => api.getAppFlowApi().getMyDay(date: Branch.dateText(day)),
    );
    return {for (final flow in flows) flow.appointment.id: _flow(flow)};
  });

  static VisitFlow _flow(dto.AppointmentFlowResponse flow) => VisitFlow(
    steps: [
      for (final step in flow.steps)
        VisitStep(
          id: step.id,
          lineId: step.lineId,
          kind: _kind(step.type),
          actor: switch (step.actor) {
            dto.FlowStepActor.FRONT_DESK => VisitStepActor.frontDesk,
            dto.FlowStepActor.CLIENT => VisitStepActor.client,
            dto.FlowStepActor.PROFESSIONAL => VisitStepActor.professional,
          },
          status: switch (step.status) {
            dto.FlowStepStatus.PENDING => VisitStepStatus.pending,
            dto.FlowStepStatus.DONE => VisitStepStatus.done,
            dto.FlowStepStatus.SKIPPED => VisitStepStatus.skipped,
          },
        ),
    ],
    consentSigned: {
      for (final line in flow.lines)
        if (line.consentSigned) line.lineId,
    },
    questionnaireMissing: {
      for (final line in flow.lines)
        if (line.questionnaireMissing) line.lineId,
    },
  );

  @override
  Future<void> completeRegistration(String appointmentId) => _guarded(
    () => _client.send(
      (api) => api.getAppFlowApi().completeFlowRegistration(id: appointmentId),
    ),
  );

  @override
  Future<List<SkipReason>> skipReasons(VisitStepKind kind) =>
      _guarded(() async {
        final reasons = await _client.send(
          (api) => api.getAppFlowApi().listSkipReasons(
            stepType: _type(kind),
            active: true,
          ),
        );
        return [
          for (final reason in reasons)
            SkipReason(id: reason.id, description: reason.description),
        ];
      });

  @override
  Future<void> skipStep(
    String appointmentId,
    String stepId, {
    String? reasonId,
    String? reasonText,
  }) => _guarded(() async {
    await _client.send(
      (api) => api.getAppFlowApi().skipFlowStep(
        id: appointmentId,
        stepId: stepId,
        stepSkipRequest: dto.StepSkipRequest(
          reasonId: reasonId,
          reasonText: reasonText,
        ),
      ),
    );
  });

  @override
  Future<void> requestConsentAgain(String appointmentId, String lineId) =>
      _guarded(() async {
        await _client.send(
          (api) => api.getAppFlowApi().requestConsentAgain(
            id: appointmentId,
            lineId: lineId,
          ),
        );
      });

  static VisitStepKind _kind(dto.FlowStepType type) => switch (type) {
    dto.FlowStepType.REGISTRATION_DATA => VisitStepKind.registrationData,
    dto.FlowStepType.PRIVACY_POLICY => VisitStepKind.privacyPolicy,
    dto.FlowStepType.PHOTO_AUTHORIZATION => VisitStepKind.photoAuthorization,
    dto.FlowStepType.HEALTH_QUESTIONNAIRE => VisitStepKind.healthQuestionnaire,
    dto.FlowStepType.CONSENT => VisitStepKind.consent,
    dto.FlowStepType.PHOTOS_BEFORE => VisitStepKind.photosBefore,
    dto.FlowStepType.SESSION_NOTES => VisitStepKind.sessionNotes,
    dto.FlowStepType.PHOTOS_AFTER => VisitStepKind.photosAfter,
  };

  static dto.FlowStepType _type(VisitStepKind kind) => switch (kind) {
    VisitStepKind.registrationData => dto.FlowStepType.REGISTRATION_DATA,
    VisitStepKind.privacyPolicy => dto.FlowStepType.PRIVACY_POLICY,
    VisitStepKind.photoAuthorization => dto.FlowStepType.PHOTO_AUTHORIZATION,
    VisitStepKind.healthQuestionnaire => dto.FlowStepType.HEALTH_QUESTIONNAIRE,
    VisitStepKind.consent => dto.FlowStepType.CONSENT,
    VisitStepKind.photosBefore => dto.FlowStepType.PHOTOS_BEFORE,
    VisitStepKind.sessionNotes => dto.FlowStepType.SESSION_NOTES,
    VisitStepKind.photosAfter => dto.FlowStepType.PHOTOS_AFTER,
  };

  @override
  Future<void> finishService(String appointmentId, String lineId) =>
      _guarded(() async {
        await _client.send(
          (api) => api.getAppAppointmentsApi().finishAppointmentLine(
            id: appointmentId,
            lineId: lineId,
          ),
        );
      });

  @override
  Future<VisitOutcome> dropService(
    String appointmentId,
    String lineId,
    String reason,
  ) => _guarded(() async {
    final changed = await _client.send(
      (api) => api.getAppAppointmentsApi().markAppointmentLineNotPerformed(
        id: appointmentId,
        lineId: lineId,
        lineNotPerformedRequest: dto.LineNotPerformedRequest(reason: reason),
      ),
    );
    return _outcome(changed);
  });

  @override
  Future<void> extendDeposit(String appointmentId, DateTime due) =>
      _guarded(() async {
        final branch = await _branches.main();
        await _client.send(
          (api) => api.getAppAppointmentsApi().extendDepositDeadline(
            id: appointmentId,
            depositDeadlineRequest: dto.DepositDeadlineRequest(
              dueAt: branch.instantOf(due),
            ),
          ),
        );
      });

  @override
  Future<void> addBlock({
    required String professionalId,
    required DateTime day,
    required int startMinute,
    required int endMinute,
    required String reason,
  }) => _guarded(() async {
    final branch = await _branches.main();
    DateTime at(int minute) => branch.instantOf(
      DateTime(day.year, day.month, day.day, minute ~/ 60, minute % 60),
    );
    await _client.send(
      (api) => api.getAppAgendaApi().addEmployeeBlock(
        employeeBlockRequest: dto.EmployeeBlockRequest(
          employeeId: professionalId,
          startsAt: at(startMinute),
          endsAt: at(endMinute),
          reason: reason,
        ),
      ),
    );
  });

  @override
  Future<void> removeBlock(String blockId) => _guarded(
    () => _client.send(
      (api) => api.getAppAgendaApi().removeEmployeeBlock(id: blockId),
    ),
  );

  @override
  Future<List<OfflineOutcome>> syncOffline(
    List<OfflineAction> actions,
  ) => _guarded(() async {
    final synced = await _client.send(
      (api) => api.getAppOfflineApi().syncOfflineActions(
        offlineSyncRequest: dto.OfflineSyncRequest(
          actions: [
            for (final action in actions)
              dto.OfflineActionRequest(
                id: action.id,
                type: switch (action.kind) {
                  OfflineActionKind.arrived => dto.OfflineActionType.ARRIVED,
                  OfflineActionKind.lineStarted =>
                    dto.OfflineActionType.LINE_STARTED,
                  OfflineActionKind.lineFinished =>
                    dto.OfflineActionType.LINE_FINISHED,
                },
                appointmentId: action.appointmentId,
                lineId: action.lineId,
                occurredAt: action.at.toUtc(),
                pin: action.pin,
                alertsAcknowledged: action.alertsAcknowledged,
              ),
          ],
        ),
      ),
    );
    final results = {for (final result in synced.results) result.id: result};
    return [
      for (final action in actions)
        OfflineOutcome(
          action: action,
          applied:
              results[action.id]?.status ==
              dto.OfflineActionResultStatusEnum.APPLIED,
          why: results[action.id]?.errorMessage,
        ),
    ];
  });

  Future<T> _guarded<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on ApiUnreachable {
      throw const AgendaFailure(AgendaFailureReason.unreachable);
    } on ApiRejection catch (rejection) {
      throw AgendaFailure(
        _reasons[rejection.code] ?? AgendaFailureReason.unexpected,
      );
    } on ApiFailure {
      throw const AgendaFailure(AgendaFailureReason.unexpected);
    }
  }
}
