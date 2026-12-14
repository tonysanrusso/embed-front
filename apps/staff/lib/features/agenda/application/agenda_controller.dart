import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/agenda_failure.dart';
import '../domain/model/agenda_day.dart';
import '../domain/model/agenda_week.dart';
import '../domain/model/client_alerts.dart';
import '../domain/model/offline_action.dart';
import '../domain/model/photo_moment.dart';
import '../domain/model/session_note.dart';
import '../domain/model/visit_action.dart';
import '../domain/model/visit_outcome.dart';
import '../domain/port/agenda_gateway.dart';
import 'agenda_ports.dart';
import 'agenda_state.dart';
import 'agenda_week_provider.dart';
import 'offline_desk.dart';
import 'visit_action_result.dart';
import 'visit_flow_providers.dart';

final agendaControllerProvider =
    NotifierProvider.autoDispose<AgendaController, AgendaState>(
      AgendaController.new,
    );

/// Lleva la vista del día de la agenda: qué día se ve, su contenido y su puesta al día
/// cuando otra tablet cambia algo.
class AgendaController extends Notifier<AgendaState> {
  String? _cursor;

  AgendaGateway get _gateway => ref.read(agendaGatewayProvider);

  @override
  AgendaState build() {
    unawaited(_start());
    return const AgendaState(loading: true);
  }

  Future<void> showPreviousDay() => _show(_shift(-1));

  Future<void> showNextDay() => _show(_shift(1));

  /// El mismo día de la semana anterior, o de la siguiente: así se mueve la vista de la
  /// semana, que es la del día que se ve.
  Future<void> showPreviousWeek() => _show(_shift(-AgendaWeek.length));

  Future<void> showNextWeek() => _show(_shift(AgendaWeek.length));

  Future<void> showToday() => _show(state.today);

  /// Pasa a ver ese día.
  Future<void> showDay(DateTime day) => _show(day);

  /// Vuelve a intentar cargar el día tras un fallo.
  Future<void> retry() => state.day == null ? _start() : _show(state.day);

  /// Se pone al día: actualiza la hora y, si otra tablet ha cambiado alguna cita, recarga
  /// el día sin que nadie toque nada. Lo llama la pantalla cada pocos segundos.
  Future<void> refresh() async {
    final day = state.day;
    if (day == null) {
      return;
    }
    try {
      final moment = await _gateway.now();
      final changes = await _gateway.changesSince(_cursor);
      _cursor = changes.cursor;
      // Hay conexión: lo apuntado sin ella se envía antes de volver a leer el día.
      final sent = await ref.read(offlineDeskProvider.notifier).recovered();
      final schedule = changes.changed || sent
          ? await _gateway.loadDay(day)
          : null;
      if (!ref.mounted || state.day != day) {
        return;
      }
      // Lo que cambió en otra tablet puede ser un paso de una cita que está abierta; y al
      // cambiar de día, «Mi día» es otro.
      if (changes.changed || moment.day != state.today) {
        _stepsChanged();
      }
      state = AgendaState(
        today: moment.day,
        day: day,
        schedule: schedule == null ? state.schedule : _shown(schedule),
        nowMinute: moment.minuteOfDay,
        failure: schedule == null ? state.failure : null,
      );
    } on AgendaFailure catch (failure) {
      // Una puesta al día fallida no borra lo que se ve: se reintenta en la siguiente.
      if (failure.reason == AgendaFailureReason.unreachable && ref.mounted) {
        ref.read(offlineDeskProvider.notifier).lost();
      }
    }
  }

  /// Lleva la visita de una cita a su siguiente punto y vuelve a cargar el día, para que
  /// se vea ya cómo ha quedado.
  Future<VisitActionResult> act(
    String appointmentId,
    VisitAction action, {
    String? reason,
  }) async {
    try {
      final outcome = await _gateway.act(appointmentId, action, reason: reason);
      await reload();
      return VisitActionResult.done(outcome);
    } on AgendaFailure catch (failure) {
      // Sin conexión, la llegada se apunta en la tablet y se envía al volver.
      if (failure.reason == AgendaFailureReason.unreachable &&
          action == VisitAction.arrive) {
        await _queue(OfflineActionKind.arrived, appointmentId);
        return VisitActionResult.done(VisitOutcome.done);
      }
      // Si la cita ya no estaba como se veía, se enseña cómo está ahora.
      if (failure.reason == AgendaFailureReason.outdated) {
        await reload();
      }
      return VisitActionResult.failed(failure);
    }
  }

  /// Apunta en la tablet algo que no se ha podido enviar por falta de conexión, y lo deja
  /// ya hecho en el día que se ve.
  Future<void> _queue(
    OfflineActionKind kind,
    String appointmentId, {
    String? lineId,
    String? pin,
    bool alertsAcknowledged = false,
  }) async {
    final appointment = state.schedule?.appointment(appointmentId);
    final service = appointment?.services
        .where((service) => service.lineId == lineId)
        .firstOrNull;
    final action = OfflineAction(
      id: OfflineDesk.newId(),
      kind: kind,
      appointmentId: appointmentId,
      lineId: lineId,
      at: DateTime.now().toUtc(),
      about: [?appointment?.clientName, ?service?.serviceName].join(' · '),
      pin: pin,
      alertsAcknowledged: alertsAcknowledged,
    );
    await ref.read(offlineDeskProvider.notifier).queue(action);
    final schedule = state.schedule;
    if (ref.mounted && schedule != null) {
      state = AgendaState(
        today: state.today,
        day: state.day,
        schedule: schedule.applying(action),
        nowMinute: state.nowMinute,
      );
    }
  }

  /// El día como se enseña: con lo apuntado sin conexión que aún no se ha enviado.
  AgendaDay _shown(AgendaDay schedule) => ref
      .read(offlineDeskProvider)
      .pending
      .fold(schedule, (day, action) => day.applying(action));

  /// Las alertas de una clienta antes de iniciarle un servicio; `null` si no tiene. Sin
  /// conexión no se puede saber: se devuelve que no se sabe, para preguntar igual. Lanza
  /// un `AgendaFailure` si no se pueden consultar por otro motivo.
  Future<ClientAlerts?> clientAlerts(
    String clientId, {
    required bool withContent,
  }) async {
    try {
      return await _gateway.clientAlerts(clientId, withContent: withContent);
    } on AgendaFailure catch (failure) {
      if (failure.reason != AgendaFailureReason.unreachable) {
        rethrow;
      }
      ref.read(offlineDeskProvider.notifier).lost();
      return const ClientAlerts.unknown();
    }
  }

  /// Empieza un servicio. Devuelve por qué no se ha podido, o `null` si ha empezado.
  Future<AgendaFailure?> startService(
    String appointmentId,
    String lineId, {
    required bool alertsAcknowledged,
    String? pin,
  }) async {
    final failure = await _advance(
      () => _gateway.startService(
        appointmentId,
        lineId,
        alertsAcknowledged: alertsAcknowledged,
        pin: pin,
      ),
    );
    if (failure?.reason != AgendaFailureReason.unreachable) {
      return failure;
    }
    // Sin conexión se apunta en la tablet; el PIN, si lo lleva, se comprueba al enviar.
    await _queue(
      OfflineActionKind.lineStarted,
      appointmentId,
      lineId: lineId,
      pin: pin,
      alertsAcknowledged: alertsAcknowledged,
    );
    return null;
  }

  /// Omite un paso del flujo de la cita, con un motivo de la lista o uno escrito. Devuelve
  /// por qué no se ha podido, o `null`.
  Future<AgendaFailure?> skipStep(
    String appointmentId,
    String stepId, {
    String? reasonId,
    String? reasonText,
  }) => _advance(
    () => _gateway.skipStep(
      appointmentId,
      stepId,
      reasonId: reasonId,
      reasonText: reasonText,
    ),
  );

  /// Pide firmar de nuevo el consentimiento de un servicio que lo tenía vigente de otro
  /// día. Devuelve por qué no se ha podido, o `null`.
  Future<AgendaFailure?> requestConsentAgain(
    String appointmentId,
    String lineId,
  ) => _advance(() => _gateway.requestConsentAgain(appointmentId, lineId));

  /// Da por completos los datos de la clienta de una cita, que acaban de rectificarse.
  /// Devuelve por qué no se ha podido, o `null`.
  Future<AgendaFailure?> completeRegistration(String appointmentId) =>
      _advance(() => _gateway.completeRegistration(appointmentId));

  /// Acaba un servicio. Devuelve por qué no se ha podido, o `null` si ha acabado.
  Future<AgendaFailure?> finishService(
    String appointmentId,
    String lineId,
  ) async {
    final failure = await _advance(
      () => _gateway.finishService(appointmentId, lineId),
    );
    if (failure?.reason != AgendaFailureReason.unreachable) {
      return failure;
    }
    // Sin conexión se apunta en la tablet, con la hora a la que acabó de verdad.
    await _queue(OfflineActionKind.lineFinished, appointmentId, lineId: lineId);
    return null;
  }

  /// Guarda la nota de la sesión de un servicio y, si [finish], lo finaliza. Con [complete]
  /// la nota se da por terminada; sin ello se guarda lo que haya y queda pendiente. Devuelve
  /// por qué no se ha podido, o `null`.
  Future<AgendaFailure?> writeSessionNote(
    String appointmentId,
    String lineId, {
    required SessionNote note,
    required Map<String, String> values,
    required String observations,
    required bool complete,
    required bool finish,
  }) => _advance(() async {
    // Primero la nota: si no se puede guardar, el servicio sigue en curso y no se pierde.
    if (complete || note.anythingIn(values, observations)) {
      await ref
          .read(sessionGatewayProvider)
          .saveNote(
            appointmentId,
            lineId,
            values: note.toSave(values),
            observations: observations,
            complete: complete,
          );
    }
    if (finish) {
      await _gateway.finishService(appointmentId, lineId);
    }
  });

  /// Añade una foto de la sesión de un servicio. No recarga el día, que no cambia: solo los
  /// pasos de la cita, porque con la primera foto el suyo queda hecho. Devuelve por qué no
  /// se ha podido, o `null`.
  Future<AgendaFailure?> addPhoto(
    String appointmentId,
    String lineId, {
    required PhotoMoment moment,
    required Uint8List photo,
  }) async {
    try {
      await ref
          .read(sessionGatewayProvider)
          .addPhoto(appointmentId, lineId, moment: moment, photo: photo);
      _stepsChanged();
      return null;
    } on AgendaFailure catch (failure) {
      return failure;
    }
  }

  /// Marca que un servicio no se realiza, y dice cómo ha quedado la cita: si era lo único
  /// que quedaba y no se ha hecho nada, la visita entera queda como no realizada.
  Future<VisitActionResult> dropService(
    String appointmentId,
    String lineId,
    String reason,
  ) async {
    var outcome = VisitOutcome.done;
    final failure = await _advance(() async {
      outcome = await _gateway.dropService(appointmentId, lineId, reason);
    });
    return failure == null
        ? VisitActionResult.done(outcome)
        : VisitActionResult.failed(failure);
  }

  /// Da más plazo al adelanto de una cita: su hueco se guarda hasta [due], en el reloj de
  /// la sede. Devuelve por qué no se ha podido, o `null`.
  Future<AgendaFailure?> extendDeposit(String appointmentId, DateTime due) =>
      _advance(() => _gateway.extendDeposit(appointmentId, due));

  /// Bloquea un rato del día que se ve a una profesional. Devuelve por qué no se ha
  /// podido, o `null`.
  Future<AgendaFailure?> addBlock({
    required String professionalId,
    required int startMinute,
    required int endMinute,
    required String reason,
  }) {
    final day = state.day;
    if (day == null) {
      return Future.value(const AgendaFailure(AgendaFailureReason.outdated));
    }
    return _advance(
      () => _gateway.addBlock(
        professionalId: professionalId,
        day: day,
        startMinute: startMinute,
        endMinute: endMinute,
        reason: reason,
      ),
    );
  }

  /// Quita un bloqueo de agenda. Devuelve por qué no se ha podido, o `null`.
  Future<AgendaFailure?> removeBlock(String blockId) =>
      _advance(() => _gateway.removeBlock(blockId));

  /// Hace un cambio en una cita y vuelve a cargar el día, para que se vea ya.
  Future<AgendaFailure?> _advance(Future<void> Function() change) async {
    try {
      await change();
      await reload();
      return null;
    } on AgendaFailure catch (failure) {
      if (failure.reason == AgendaFailureReason.outdated) {
        await reload();
      }
      return failure;
    }
  }

  /// Vuelve a cargar el día que se ve, sin quitarlo de la pantalla, y da por caducados los
  /// pasos de las citas abiertas. Lo llama quien acaba de cambiar una cita desde fuera de
  /// la agenda: una reserva, un cambio de hora, lo que la clienta firma en la tablet. Si
  /// falla, lo recoge la siguiente puesta al día.
  Future<void> reload() async {
    final day = state.day;
    if (day == null) {
      return;
    }
    _stepsChanged();
    try {
      final schedule = await _gateway.loadDay(day);
      if (ref.mounted && state.day == day) {
        state = AgendaState(
          today: state.today,
          day: day,
          schedule: _shown(schedule),
          nowMinute: state.nowMinute,
        );
      }
    } on AgendaFailure {
      return;
    }
  }

  /// Da por caducado lo que sale de las citas además del día que se ve: los pasos del
  /// detalle abierto, «Mi día» y la vista de la semana.
  void _stepsChanged() {
    ref.invalidate(agendaWeekProvider);
    ref.invalidate(visitFlowProvider);
    ref.invalidate(myDaySourceProvider);
  }

  Future<void> _start() async {
    try {
      // Lo que quedó por enviar de una vez anterior sale con la primera puesta al día.
      await ref.read(offlineDeskProvider.notifier).restore();
      final moment = await _gateway.now();
      if (!ref.mounted) {
        return;
      }
      state = AgendaState(
        today: moment.day,
        day: moment.day,
        nowMinute: moment.minuteOfDay,
        loading: true,
      );
      await _load(moment.day);
    } on AgendaFailure catch (failure) {
      if (ref.mounted) {
        state = AgendaState(failure: failure);
      }
    }
  }

  Future<void> _show(DateTime? day) async {
    if (day == null) {
      return;
    }
    state = AgendaState(
      today: state.today,
      day: day,
      nowMinute: state.nowMinute,
      loading: true,
    );
    await _load(day);
  }

  Future<void> _load(DateTime day) async {
    try {
      final schedule = await _gateway.loadDay(day);
      // Si mientras tanto se ha pasado a otro día, esta respuesta ya no interesa.
      if (ref.mounted && state.day == day) {
        state = AgendaState(
          today: state.today,
          day: day,
          schedule: schedule,
          nowMinute: state.nowMinute,
        );
      }
    } on AgendaFailure catch (failure) {
      if (ref.mounted && state.day == day) {
        state = AgendaState(
          today: state.today,
          day: day,
          nowMinute: state.nowMinute,
          failure: failure,
        );
      }
    }
  }

  DateTime? _shift(int days) {
    final day = state.day;
    return day == null
        ? null
        : DateTime.utc(day.year, day.month, day.day + days);
  }
}
