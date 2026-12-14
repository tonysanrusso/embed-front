import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/client_words.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../core/ui/clock_text.dart';
import '../../../../core/ui/money_text.dart';
import '../../../../core/ui/widgets/fit_or_scroll.dart';
import '../../../../core/ui/widgets/tag_chips.dart';

import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/agenda_controller.dart';
import '../../application/offline_desk.dart';
import '../../application/visit_flow_providers.dart';
import '../../domain/model/agenda_appointment.dart';
import '../../domain/model/agenda_failure.dart';
import '../../domain/model/agenda_viewer.dart';
import '../../domain/model/appointment_service.dart';
import '../../domain/model/appointment_status.dart';
import '../../domain/model/client_alerts.dart';
import '../../domain/model/photo_moment.dart';
import '../../domain/model/visit_action.dart';
import '../../domain/model/visit_flow.dart';
import '../../domain/model/visit_outcome.dart';
import '../../domain/model/visit_step.dart';
import '../session_task.dart';

import 'package:embed_shared/ui/widgets/choice_card.dart';

import 'consent_start.dart';
import 'panel_prompt.dart';
import 'skip_step_prompt.dart';
import 'visit_steps_list.dart';

/// El detalle de una cita, en un panel sobre la agenda: de quién es, qué se le hace, qué
/// cuesta y lo siguiente que toca hacer con ella.
///
/// Recepción lleva la visita (confirmar, llegada, cancelar, no se presentó) y cada
/// profesional sus servicios (iniciar, finalizar, no se realiza), que recepción puede
/// avanzar en su nombre. «Cancelar» es para la visita entera, y pregunta qué ha pasado;
/// «No se realiza», para un servicio de una visita que sigue. Cuando la clienta llega aparecen los pasos de antes de pasar a
/// cabina: lo que le toca a ella se hace entregándole la tablet. Lo que no tiene vuelta
/// atrás, y las alertas de la clienta antes de empezar, se preguntan aquí mismo, sin abrir
/// otra ventana.
class AppointmentPanel extends ConsumerStatefulWidget {
  const AppointmentPanel({
    required this.appointment,
    required this.dayText,
    required this.upcoming,
    required this.viewer,
    required this.onClose,
    required this.onDone,
    required this.onMove,
    required this.onHandOver,
    required this.onCompleteData,
    required this.onCharge,
    required this.onSession,
    super.key,
  });

  final AgendaAppointment appointment;

  /// El día de la cita, ya escrito.
  final String dayText;

  /// La cita es de un día que aún no ha llegado. Nadie llega ni falta antes de su día: se
  /// puede confirmar, cambiar o cancelar, y si viene antes, se le cambia la cita a hoy.
  final bool upcoming;

  /// Quien tiene la sesión: de ello depende lo que puede hacer con la cita.
  final AgendaViewer viewer;
  final VoidCallback onClose;

  /// Una acción ha salido bien y la cita ha quedado así. La agenda ya está al día.
  final ValueChanged<VisitOutcome> onDone;

  /// Abre «Mover la cita»; `null` si quien tiene la sesión no puede mover citas.
  final VoidCallback? onMove;

  /// Pasa la tablet a la clienta para que haga lo que le toca.
  final VoidCallback onHandOver;

  /// Abre los datos de la clienta para completar los que sus servicios exigen.
  final VoidCallback onCompleteData;

  /// Abre el cobro de la cita, o el de su adelanto si aún lo espera; `null` si quien mira
  /// no puede cobrar.
  final VoidCallback? onCharge;

  /// Abre, a pantalla completa, lo que se hace con la sesión de un servicio: sus fotos de
  /// antes o su cierre con notas y fotos de después.
  final void Function(SessionTask task, AppointmentService service) onSession;

  @override
  ConsumerState<AppointmentPanel> createState() => _AppointmentPanelState();
}

/// Lo que el panel está preguntando antes de hacer algo.
sealed class _Prompt {
  const _Prompt();
}

/// La visita entera no se va a hacer: hay que decir qué ha pasado.
final class _CancelPrompt extends _Prompt {
  const _CancelPrompt();
}

/// La clienta no se ha presentado.
final class _NoShowPrompt extends _Prompt {
  const _NoShowPrompt();
}

/// La clienta tiene alertas: hay que tenerlas en cuenta antes de iniciar el servicio.
final class _AlertsPrompt extends _Prompt {
  const _AlertsPrompt(this.service, this.alerts);

  final AppointmentService service;
  final ClientAlerts alerts;
}

/// Un servicio no se va a realizar: hace falta el motivo.
final class _DropPrompt extends _Prompt {
  const _DropPrompt(this.service);

  final AppointmentService service;
}

/// Se va a pedir firmar de nuevo un consentimiento que seguía vigente.
final class _ConsentAgainPrompt extends _Prompt {
  const _ConsentAgainPrompt(this.service);

  final AppointmentService service;
}

/// Un servicio con consentimiento: su profesional lo inicia con su PIN, tras ver las
/// alertas de la clienta si las tiene.
final class _ConsentPrompt extends _Prompt {
  const _ConsentPrompt(this.service, this.alerts);

  final AppointmentService service;
  final ClientAlerts? alerts;
}

/// Omitir un paso de los de antes de pasar a cabina.
final class _SkipPrompt extends _Prompt {
  const _SkipPrompt();
}

class _AppointmentPanelState extends ConsumerState<AppointmentPanel> {
  // El alto para el que está compuesto el panel: el de una tablet en horizontal, menos su
  // margen.
  static const _contentHeight = 700.0;

  final _reason = TextEditingController();

  _Prompt? _prompt;

  /// Lo que se ha elegido como respuesta a por qué se cancela.
  VisitAction? _cancelAs;

  /// Se ha marcado que las alertas se han tenido en cuenta.
  bool _acknowledged = false;
  bool _busy = false;
  AgendaFailure? _failure;

  /// El PIN tecleado para iniciar un servicio con consentimiento no ha valido.
  bool _pinRejected = false;

  AgendaController get _controller =>
      ref.read(agendaControllerProvider.notifier);

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  void _ask(_Prompt prompt) => setState(() {
    _reason.clear();
    _acknowledged = false;
    _pinRejected = false;
    _failure = null;
    _prompt = prompt;
    // Viene marcada la primera respuesta, que es la de casi siempre.
    _cancelAs = prompt is _CancelPrompt
        ? widget.appointment.cancelChoices.firstOrNull
        : null;
  });

  /// El servicio lo realiza quien tiene la sesión.
  bool _own(AppointmentService service) =>
      service.professionalId == widget.viewer.employeeId;

  void _back() => setState(() => _prompt = null);

  /// El motivo que hay escrito ahora mismo; `null` si no hay ninguno.
  String? get _typedReason {
    final reason = _reason.text.trim();
    return reason.isEmpty ? null : reason;
  }

  /// Lleva la visita a su siguiente punto. [reason] es por qué no se va a hacer, cuando
  /// se cancela.
  Future<void> _runVisit(VisitAction action, {String? reason}) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    // Al cancelar, la cita sale del día y este panel se cierra antes de que la acción
    // vuelva: el aviso de que ha salido bien no puede depender de que siga montado.
    final onDone = widget.onDone;
    final result = await _controller.act(
      widget.appointment.id,
      action,
      reason: reason,
    );
    final outcome = result.outcome;
    if (outcome != null) {
      onDone(outcome);
    }
    _settle(result.failure);
  }

  /// Un servicio no se realiza. Si era lo único que quedaba y no se ha hecho nada, la
  /// visita entera acaba sin hacerse: sale del día, como si se hubiera cancelado.
  Future<void> _drop(AppointmentService service, String reason) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    final onDone = widget.onDone;
    final result = await _controller.dropService(
      widget.appointment.id,
      service.lineId,
      reason,
    );
    final outcome = result.outcome;
    if (outcome != null && outcome.over) {
      onDone(outcome);
    }
    _settle(result.failure);
  }

  /// Inicia un servicio. Si la clienta tiene alertas, antes las enseña y espera a que
  /// quien lo inicia confirme que se han tenido en cuenta; si el servicio lleva
  /// consentimiento, pide además el PIN de su profesional.
  Future<void> _start(AppointmentService service) async {
    final clientId = widget.appointment.clientId;
    setState(() {
      _busy = true;
      _failure = null;
    });
    ClientAlerts? alerts;
    if (clientId != null) {
      try {
        alerts = await _controller.clientAlerts(
          clientId,
          withContent: widget.viewer.clinicalPermission,
        );
      } on AgendaFailure catch (failure) {
        _settle(failure);
        return;
      }
    }
    if (service.requiresConsent || alerts != null) {
      if (mounted) {
        setState(() => _busy = false);
        _ask(
          service.requiresConsent
              ? _ConsentPrompt(service, alerts)
              : _AlertsPrompt(service, alerts!),
        );
      }
      return;
    }
    await _advance(
      () => _controller.startService(
        widget.appointment.id,
        service.lineId,
        alertsAcknowledged: false,
      ),
    );
  }

  /// La profesional ha tecleado su PIN: empieza su servicio con consentimiento. Si el PIN
  /// no vale, se le deja probar otra vez sin perder lo que ya ha marcado.
  Future<void> _startWithPin(_ConsentPrompt prompt, String pin) async {
    setState(() {
      _busy = true;
      _pinRejected = false;
    });
    final failure = await _controller.startService(
      widget.appointment.id,
      prompt.service.lineId,
      alertsAcknowledged: prompt.alerts != null,
      pin: pin,
    );
    if (failure?.reason == AgendaFailureReason.wrongPin) {
      if (mounted) {
        setState(() {
          _busy = false;
          _pinRejected = true;
        });
      }
      return;
    }
    _settle(failure);
  }

  /// Cómo se inicia un servicio pendiente; `null` si quien tiene la sesión no puede
  /// todavía. Uno con consentimiento solo lo inicia su profesional, y ya firmado.
  VoidCallback? _starter(AppointmentService service, VisitFlow? flow) {
    if (service.requiresConsent &&
        !(_own(service) &&
            (flow?.consentSigned.contains(service.lineId) ?? false))) {
      return null;
    }
    // Con el cuestionario de salud sin responder ni omitir, tampoco: el servidor lo rechaza.
    if (flow?.questionnaireMissing.contains(service.lineId) ?? false) {
      return null;
    }
    return () => _start(service);
  }

  /// Hace un cambio en un servicio y deja el panel como quede la cita.
  Future<void> _advance(Future<AgendaFailure?> Function() change) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    _settle(await change());
  }

  void _settle(AgendaFailure? failure) {
    if (mounted) {
      setState(() {
        _busy = false;
        _prompt = null;
        _failure = failure;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final appointment = widget.appointment;
    final viewer = widget.viewer;
    final failure = _failure;
    final phone = appointment.clientPhone;
    final next = appointment.nextService(viewer);
    final prompt = _prompt;
    // Los pasos existen desde que la clienta llega, y solo si tiene ficha. Con la visita ya
    // acabada siguen haciendo falta: pueden quedar notas de sesión por escribir.
    final flowState =
        (appointment.attending || appointment.visit == VisitStatus.completed) &&
            appointment.clientId != null
        ? ref.watch(visitFlowProvider(appointment.id))
        : null;
    final flow = flowState?.value;
    final beforeCabin = flow?.beforeCabin ?? const <VisitStep>[];
    // Los consentimientos que no se le piden hoy porque los firmó otro día y siguen
    // vigentes. Solo mientras el servicio no ha empezado: después ya es historia.
    final covered = [
      for (final service in appointment.services)
        if (service.consentCover != null &&
            service.status == LineStatus.pending &&
            appointment.attending)
          service,
    ];
    final serviceNames = {
      for (final service in appointment.services)
        service.lineId: service.serviceName,
    };

    return Stack(
      children: [
        _panel(
          l10n,
          text,
          appointment: appointment,
          next: next,
          flow: flow,
          flowFailed: flowState != null && flowState.hasError && flow == null,
          beforeCabin: beforeCabin,
          covered: covered,
          serviceNames: serviceNames,
          failure: failure,
          phone: phone,
        ),
        if (prompt is _ConsentPrompt)
          Positioned.fill(
            child: ConsentStart(
              service: prompt.service,
              clientName:
                  appointment.clientName ??
                  l10n.agendaWalkIn(ClientWords.of(context).singularTitle),
              alerts: prompt.alerts,
              busy: _busy,
              failure: _pinRejected ? l10n.errorWrongPin : null,
              onStart: (pin) => _startWithPin(prompt, pin),
              onCancel: _back,
            ),
          ),
      ],
    );
  }

  Widget _panel(
    AppLocalizations l10n,
    TextTheme text, {
    required AgendaAppointment appointment,
    required AppointmentService? next,
    required VisitFlow? flow,
    required bool flowFailed,
    required List<VisitStep> beforeCabin,
    required List<AppointmentService> covered,
    required Map<String, String> serviceNames,
    required AgendaFailure? failure,
    required String? phone,
  }) {
    final prompt = _prompt;
    return Row(
      children: [
        Expanded(
          child: Semantics(
            button: true,
            label: l10n.detailClose,
            child: GestureDetector(
              onTap: widget.onClose,
              child: const ColoredBox(
                color: AppColors.veil,
                child: SizedBox.expand(),
              ),
            ),
          ),
        ),
        Material(
          color: AppColors.white,
          child: Container(
            width: 480,
            padding: const EdgeInsets.all(28),
            // Con el teclado en pantalla el panel se desliza entero, sin aplastarse.
            child: FitOrScroll(
              minHeight: _contentHeight,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              appointment.clientName ??
                                  l10n.agendaWalkIn(
                                    ClientWords.of(context).singularTitle,
                                  ),
                              style: text.headlineMedium?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            if (phone != null) ...[
                              const SizedBox(height: 4),
                              Text(phone, style: text.bodyMedium),
                            ],
                            // Lo que quien la atiende quiere saber antes de empezar.
                            if (appointment.clientTags.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              TagChips(tags: appointment.clientTags),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      IconButton.outlined(
                        onPressed: widget.onClose,
                        tooltip: l10n.detailClose,
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      StatusTag(
                        _visitLabel(l10n, appointment.visit),
                        tone: _visitTone(appointment.visit),
                      ),
                      _paymentTag(l10n, appointment),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.zero,
                      children: [
                        if (beforeCabin.isNotEmpty || covered.isNotEmpty) ...[
                          VisitStepsList(
                            steps: beforeCabin,
                            serviceNames: serviceNames,
                            visitOver:
                                appointment.visit == VisitStatus.completed,
                            covered: covered,
                            // Recepción, o quien hace ese servicio; y sin otra pregunta
                            // abierta en el panel.
                            onAskAgain: (service) =>
                                _busy ||
                                    _prompt != null ||
                                    !widget.viewer.mayAdvance(service)
                                ? null
                                : () => _ask(_ConsentAgainPrompt(service)),
                          ),
                          const SizedBox(height: 18),
                        ] else if (flowFailed) ...[
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  l10n.flowLoadError,
                                  style: text.bodyMedium,
                                ),
                              ),
                              TextButton(
                                onPressed: () => ref.invalidate(
                                  visitFlowProvider(appointment.id),
                                ),
                                child: Text(l10n.retry),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                        ],
                        Text(
                          widget.dayText.toUpperCase(),
                          style: text.labelSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.timeRange(
                            clockText(appointment.span.start),
                            clockText(appointment.span.end),
                          ),
                          style: text.headlineMedium?.copyWith(fontSize: 22),
                        ),
                        const SizedBox(height: 16),
                        for (final service in appointment.services) ...[
                          _ServiceRow(
                            service: service,
                            currency: appointment.currency,
                            consentMissing:
                                flow != null &&
                                service.requiresConsent &&
                                service.status == LineStatus.pending &&
                                !flow.consentSigned.contains(service.lineId),
                            actions: prompt == null
                                ? _rowActions(
                                    l10n,
                                    appointment,
                                    service,
                                    next,
                                    flow,
                                  )
                                : const [],
                          ),
                          const SizedBox(height: 10),
                        ],
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Expanded(
                                child: Text(l10n.total, style: text.bodyMedium),
                              ),
                              Text(
                                moneyText(
                                  appointment.total,
                                  appointment.currency,
                                ),
                                style: text.headlineMedium?.copyWith(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w500,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (appointment.awaitsDeposit) ...[
                          const SizedBox(height: 14),
                          NoticeBanner(
                            text: l10n.detailDepositPending(
                              moneyText(
                                appointment.deposit,
                                appointment.currency,
                              ),
                            ),
                            blocking: false,
                          ),
                          if (appointment.depositDue case final due?)
                            _depositDeadline(l10n, text, due),
                        ],
                        if (appointment.notes case final notes?) ...[
                          const SizedBox(height: 14),
                          Text(notes, style: text.bodyMedium),
                        ],
                      ],
                    ),
                  ),
                  if (failure != null) ...[
                    NoticeBanner(text: _failureText(l10n, failure)),
                    const SizedBox(height: 12),
                  ],
                  switch (prompt) {
                    // El PIN se pide en el centro de la pantalla, por encima del panel.
                    null ||
                    _ConsentPrompt() => _actions(l10n, appointment, next, flow),
                    _CancelPrompt() => _cancelPrompt(l10n, appointment),
                    _NoShowPrompt() => _noShowPrompt(l10n, text),
                    final _AlertsPrompt prompt => _alertsPrompt(
                      l10n,
                      text,
                      prompt,
                    ),
                    final _DropPrompt prompt => _dropPrompt(
                      l10n,
                      text,
                      appointment,
                      prompt.service,
                    ),
                    final _ConsentAgainPrompt prompt => PanelPrompt(
                      title: l10n.consentAskAgainTitle,
                      confirmLabel: l10n.consentAskAgainConfirm,
                      irreversible: false,
                      onConfirm: _busy
                          ? null
                          : () => _advance(
                              () => _controller.requestConsentAgain(
                                widget.appointment.id,
                                prompt.service.lineId,
                              ),
                            ),
                      onBack: _busy ? null : _back,
                      children: [
                        Text(
                          l10n.consentAskAgainWarning(
                            prompt.service.serviceName,
                          ),
                          style: text.bodyMedium,
                        ),
                      ],
                    ),
                    _SkipPrompt() => SkipStepPrompt(
                      steps: flow?.skippable ?? const [],
                      serviceNames: serviceNames,
                      busy: _busy,
                      onConfirm: (step, {reasonId, reasonText}) => _advance(
                        () => _controller.skipStep(
                          appointment.id,
                          step.id,
                          reasonId: reasonId,
                          reasonText: reasonText,
                        ),
                      ),
                      onBack: _back,
                    ),
                  },
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Lo que se puede hacer con un servicio desde su fila: lo que no sea ya el botón
  /// grande de abajo.
  List<Widget> _rowActions(
    AppLocalizations l10n,
    AgendaAppointment appointment,
    AppointmentService service,
    AppointmentService? next,
    VisitFlow? flow,
  ) {
    // Finalizado sin sus notas o sin sus fotos de después: su profesional puede completarlo
    // cuando quiera.
    if (service.status == LineStatus.completed &&
        _closesSession(service, flow)) {
      return [
        TextButton(
          onPressed: _busy
              ? null
              : () => widget.onSession(SessionTask.close, service),
          child: Text(
            flow!.notesPending(service.lineId)
                ? l10n.serviceNotes
                : l10n.servicePhotosAfter,
          ),
        ),
      ];
    }
    if (!appointment.attending ||
        service.resolved ||
        !widget.viewer.mayAdvance(service)) {
      return const [];
    }
    final pending = service.status == LineStatus.pending;
    final photosBefore =
        flow != null &&
        _recordsSession(service) &&
        flow.photosDue(service.lineId, PhotoMoment.before);
    final advance = pending
        ? _starter(service, flow)
        : () => _finish(service, flow);
    return [
      if (photosBefore)
        TextButton(
          onPressed: _busy
              ? null
              : () => widget.onSession(SessionTask.photosBefore, service),
          child: Text(l10n.servicePhotosBefore),
        ),
      if (service != next && advance != null)
        TextButton(
          onPressed: _busy ? null : advance,
          child: Text(
            pending ? l10n.serviceStartShort : l10n.serviceFinishShort,
          ),
        ),
      // Si es lo único que le queda y no ha empezado, dejarlo sin hacer es no hacer la
      // visita: quien lleva la recepción tiene para eso «Cancelar». Quien solo atiende no
      // cancela, así que lo conserva.
      if (!widget.viewer.frontDesk || !appointment.isWholeVisit(service))
        TextButton(
          onPressed: _busy ? null : () => _ask(_DropPrompt(service)),
          child: Text(l10n.serviceDrop),
        ),
    ];
  }

  /// Finaliza un servicio. Si a su sesión le faltan las notas o las fotos de después y quien
  /// lo finaliza puede dejarlas hechas, lo hace desde su pantalla; si no, se finaliza sin más
  /// y quedan pendientes para su profesional.
  Future<void> _finish(AppointmentService service, VisitFlow? flow) async {
    // Sin conexión no se pueden guardar notas ni fotos: se finaliza, y quedan pendientes.
    if (!ref.read(offlineDeskProvider).offline &&
        _closesSession(service, flow)) {
      widget.onSession(SessionTask.close, service);
      return;
    }
    await _advance(
      () => _controller.finishService(widget.appointment.id, service.lineId),
    );
  }

  /// A la sesión de ese servicio le falta algo que quien tiene la sesión puede dejar
  /// hecho: sus notas o sus fotos de después. Las dos cosas piden permiso clínico, y las
  /// fotos, además, que la clienta haya respondido a su autorización.
  bool _closesSession(AppointmentService service, VisitFlow? flow) =>
      flow != null &&
      _recordsSession(service) &&
      (flow.notesPending(service.lineId) ||
          flow.photosDue(service.lineId, PhotoMoment.after));

  /// Quien tiene la sesión puede escribir en la ficha lo que pasa en ese servicio.
  bool _recordsSession(AppointmentService service) =>
      widget.viewer.clinicalPermission && widget.viewer.mayAdvance(service);

  /// Lo siguiente que toca: el paso de la visita, y el servicio que hay que iniciar o
  /// finalizar.
  Widget _actions(
    AppLocalizations l10n,
    AgendaAppointment appointment,
    AppointmentService? next,
    VisitFlow? flow,
  ) {
    final manages = widget.viewer.frontDesk;
    // La llegada también la marca quien atiende en la cita; cobrarla, quien puede.
    final receives = widget.viewer.mayReceive(appointment);
    // Los datos de su ficha los completa quien la recibe: sin nadie en recepción, quien
    // la atiende no podría seguir si su servicio los exige.
    final completes = receives;
    final charge = widget.viewer.mayCharge(appointment)
        ? widget.onCharge
        : null;
    final onMove = appointment.canMove ? widget.onMove : null;
    // Sin sus datos completos no puede firmar: antes de darle la tablet, se completan.
    final dataFirst =
        appointment.attending && flow != null && flow.registrationPending;
    final handsOver =
        appointment.attending &&
        flow != null &&
        flow.awaitsClient &&
        !dataFirst;
    final firstName = appointment.clientName?.split(' ').first;
    // Caben hasta tres en una fila: con menos margen que un botón suelto.
    final compact = OutlinedButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 8),
    );
    final big = FilledButton.styleFrom(minimumSize: const Size(0, 64));
    final onCharge = appointment.canCharge ? charge : null;
    // Con la visita acabada, cobrar es lo que queda; antes, es una opción más.
    final chargesFirst = appointment.visit == VisitStatus.completed;
    final secondary = [
      if (onCharge != null && !chargesFirst)
        OutlinedButton(
          onPressed: _busy ? null : onCharge,
          style: compact,
          child: Text(l10n.detailCharge),
        ),
      if (manages && appointment.canConfirm)
        OutlinedButton(
          onPressed: _busy ? null : () => _runVisit(VisitAction.confirm),
          style: compact,
          child: Text(l10n.detailConfirm),
        ),
      // Confirmada por error: se deshace.
      if (manages && appointment.canUnconfirm)
        OutlinedButton(
          onPressed: _busy ? null : () => _runVisit(VisitAction.unconfirm),
          style: compact,
          child: Text(l10n.unconfirmAction),
        ),
      if (onMove != null)
        OutlinedButton(
          onPressed: _busy ? null : onMove,
          style: compact,
          child: Text(l10n.detailMove),
        ),
      if (manages && appointment.canCancel)
        OutlinedButton(
          onPressed: _busy ? null : () => _ask(const _CancelPrompt()),
          style: compact,
          child: Text(l10n.cancel),
        ),
      if (appointment.attending && flow != null && flow.skippable.isNotEmpty)
        OutlinedButton(
          onPressed: _busy ? null : () => _ask(const _SkipPrompt()),
          style: compact,
          child: Text(l10n.skipAction),
        ),
    ];
    final startsNext = next != null && next.status == LineStatus.pending;
    final advance = next == null
        ? null
        : startsNext
        ? _starter(next, flow)
        : () => _finish(next, flow);
    final advanceLabel = next == null
        ? null
        : Text(
            startsNext
                ? l10n.serviceStart(next.serviceName)
                : l10n.serviceFinish(next.serviceName),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Mientras espera su adelanto, lo primero es cobrarlo.
        if (appointment.awaitsDeposit && charge != null) ...[
          FilledButton(
            onPressed: _busy ? null : charge,
            style: big,
            child: Text(l10n.detailChargeDeposit),
          ),
          const SizedBox(height: 12),
        ],
        if (receives && appointment.canArrive && !widget.upcoming) ...[
          FilledButton(
            onPressed: _busy ? null : () => _runVisit(VisitAction.arrive),
            style: big,
            child: Text(l10n.detailArrived),
          ),
          const SizedBox(height: 12),
        ],
        // Le faltan datos que sus servicios exigen: es lo primero, antes de que firme nada.
        // Los completa quien lleva la recepción o quien la está atendiendo; otra
        // profesional, que solo mira la cita, no.
        if (dataFirst) ...[
          Text(
            completes ? l10n.completeDataFirst : l10n.completeDataByReception,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: AppColors.inkSoft),
          ),
          const SizedBox(height: 10),
          if (completes) ...[
            FilledButton(
              onPressed: _busy ? null : widget.onCompleteData,
              style: big,
              child: Text(l10n.completeDataAction),
            ),
            const SizedBox(height: 12),
          ],
        ],
        // Mientras a la clienta le quede algo por hacer, lo siguiente es darle la tablet.
        if (handsOver) ...[
          FilledButton(
            onPressed: _busy ? null : widget.onHandOver,
            style: big,
            child: Text(
              firstName == null
                  ? l10n.handOverWalkIn
                  : l10n.handOver(firstName),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (advance != null && advanceLabel != null) ...[
          if (handsOver || (dataFirst && completes))
            OutlinedButton(
              onPressed: _busy ? null : advance,
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 56)),
              child: advanceLabel,
            )
          else
            FilledButton(
              onPressed: _busy ? null : advance,
              style: big,
              child: advanceLabel,
            ),
          const SizedBox(height: 12),
        ] else if (startsNext &&
            flow != null &&
            flow.questionnaireMissing.contains(next.lineId)) ...[
          // Que no parezca que falta el botón: se dice qué lo frena y cómo se resuelve.
          Text(
            l10n.serviceQuestionnaireFirst(next.serviceName),
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: AppColors.inkSoft),
          ),
          const SizedBox(height: 12),
        ] else if (next != null &&
            flow != null &&
            flow.consentSigned.contains(next.lineId)) ...[
          // Firmado ya, pero no es quien lo realiza: solo su profesional lo inicia.
          NoticeBanner(
            text: l10n.serviceConsentOwner(
              next.professionalName.split(' ').first,
              next.serviceName,
            ),
            blocking: false,
          ),
          const SizedBox(height: 12),
        ],
        if (onCharge != null && chargesFirst) ...[
          FilledButton(
            onPressed: _busy ? null : onCharge,
            style: big,
            child: Text(l10n.detailCharge),
          ),
          const SizedBox(height: 12),
        ],
        // Hasta tres caben en una fila si son cortos; con más, de dos en dos, para que
        // ninguno parta su texto.
        if (secondary.length > 3)
          LayoutBuilder(
            builder: (context, constraints) => Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final button in secondary)
                  SizedBox(
                    width: (constraints.maxWidth - 10) / 2,
                    child: button,
                  ),
              ],
            ),
          )
        else if (secondary.isNotEmpty)
          Row(
            children: [
              for (final (index, button) in secondary.indexed) ...[
                if (index > 0) const SizedBox(width: 10),
                Expanded(child: button),
              ],
            ],
          ),
        if (manages && appointment.canArrive && !widget.upcoming) ...[
          const SizedBox(height: 4),
          TextButton(
            onPressed: _busy ? null : () => _ask(const _NoShowPrompt()),
            child: Text(l10n.detailNoShow),
          ),
        ],
        // La llegada que se marcó por error y aún no ha tenido consecuencias se deshace,
        // discreto.
        if (receives && appointment.canUndoArrival) ...[
          const SizedBox(height: 4),
          TextButton(
            onPressed: _busy ? null : () => _runVisit(VisitAction.undoArrival),
            child: Text(l10n.undoArrivalAction),
          ),
        ],
      ],
    );
  }

  /// La visita entera no se va a hacer. Se elige qué ha pasado, porque de ello depende lo
  /// que le queda a la clienta: una falta, nada, o la visita apuntada como no realizada.
  Widget _cancelPrompt(AppLocalizations l10n, AgendaAppointment appointment) {
    final choices = appointment.cancelChoices;
    // Si la cita cambia mientras se pregunta, lo elegido puede haber dejado de valer.
    final chosen = choices.contains(_cancelAs)
        ? _cancelAs
        : choices.firstOrNull;
    // Lo que dice la clienta puede no saberse; lo que decide el centro lleva su motivo.
    final reasonOptional = chosen == VisitAction.cancelByClient;
    final now = _branchNow();
    final late = now != null && appointment.cancelsLate(now);
    return PanelPrompt(
      title: appointment.walkIn
          ? l10n.walkInCancelTitle
          : l10n.detailCancelTitle,
      confirmLabel: appointment.walkIn
          ? l10n.walkInCancelConfirm
          : l10n.detailCancelConfirm,
      onConfirm:
          _busy || chosen == null || !(reasonOptional || _typedReason != null)
          ? null
          : () => _runVisit(chosen, reason: _typedReason),
      onBack: _busy ? null : _back,
      children: [
        const SizedBox(height: 8),
        for (final choice in choices) ...[
          ChoiceCard(
            title: switch (choice) {
              VisitAction.cancelByClient => l10n.cancelByClient(
                ClientWords.sentence(ClientWords.of(context).the),
              ),
              VisitAction.leaveUnserved => l10n.cancelLeaves,
              // Con la clienta ya en el centro, lo único que el centro quita es un error.
              _ =>
                appointment.canCancelAhead
                    ? l10n.cancelByCenter
                    : l10n.cancelMistake,
            },
            detail: switch (choice) {
              VisitAction.cancelByClient =>
                late
                    ? l10n.cancelByClientLate(appointment.lateNoticeHours)
                    : l10n.cancelByClientOnTime,
              VisitAction.leaveUnserved =>
                appointment.clientId == null
                    ? l10n.cancelLeavesDetailNoFile
                    : l10n.cancelLeavesDetail,
              _ =>
                appointment.canCancelAhead
                    ? l10n.cancelByCenterDetail
                    : l10n.cancelMistakeDetail,
            },
            warns: choice == VisitAction.cancelByClient && late,
            selected: choice == chosen,
            onTap: _busy ? null : () => setState(() => _cancelAs = choice),
          ),
          const SizedBox(height: 8),
        ],
        if (appointment.payment == PaymentStatus.paid) ...[
          NoticeBanner(text: l10n.cancelPaidNotice, blocking: false),
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 4),
        TextField(
          controller: _reason,
          maxLength: 500,
          // El botón se enciende en cuanto hay motivo, si hace falta.
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: reasonOptional
                ? l10n.detailCancelReason
                : l10n.serviceDropReason,
            counterText: '',
          ),
        ),
      ],
    );
  }

  Widget _noShowPrompt(AppLocalizations l10n, TextTheme text) => PanelPrompt(
    title: l10n.detailNoShowTitle,
    confirmLabel: l10n.detailNoShowConfirm,
    onConfirm: _busy ? null : () => _runVisit(VisitAction.noShow),
    onBack: _busy ? null : _back,
    children: [Text(l10n.detailNoShowWarning, style: text.bodyMedium)],
  );

  /// Quien tiene permiso clínico lee las alertas y confirma que las ha revisado; quien no,
  /// solo sabe que existen y confirma que ha avisado a la profesional.
  Widget _alertsPrompt(
    AppLocalizations l10n,
    TextTheme text,
    _AlertsPrompt prompt,
  ) {
    final service = prompt.service;
    return PanelPrompt(
      title: l10n.alertsTitle,
      confirmLabel: l10n.alertsStart,
      irreversible: false,
      onConfirm: _busy || !_acknowledged
          ? null
          : () => _advance(
              () => _controller.startService(
                widget.appointment.id,
                service.lineId,
                alertsAcknowledged: true,
              ),
            ),
      onBack: _busy ? null : _back,
      children: [
        const SizedBox(height: 6),
        Semantics(
          liveRegion: true,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: AppColors.dangerSoft,
              borderRadius: BorderRadius.all(Radius.circular(14)),
            ),
            child: prompt.alerts.unknown
                ? Text(
                    l10n.alertsUnknown,
                    style: text.bodyLarge?.copyWith(color: AppColors.danger),
                  )
                : prompt.alerts.readable
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final (index, alert)
                          in prompt.alerts.descriptions.indexed) ...[
                        if (index > 0) const SizedBox(height: 8),
                        Text(
                          alert,
                          style: text.bodyLarge?.copyWith(color: AppColors.ink),
                        ),
                      ],
                    ],
                  )
                : Text(
                    // A quien lo realiza no se le pide que se avise a sí misma.
                    _own(service)
                        ? l10n.alertsHiddenOwn
                        : l10n.alertsHidden(service.professionalName),
                    style: text.bodyLarge?.copyWith(color: AppColors.danger),
                  ),
          ),
        ),
        const SizedBox(height: 6),
        CheckboxListTile(
          value: _acknowledged,
          onChanged: _busy
              ? null
              : (value) => setState(() => _acknowledged = value ?? false),
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(
            prompt.alerts.unknown
                ? l10n.alertsUnknownAck
                : prompt.alerts.readable
                ? l10n.alertsReviewed
                : _own(service)
                ? l10n.alertsConsulted
                : l10n.alertsWarned,
            style: text.titleMedium?.copyWith(fontSize: 16),
          ),
        ),
      ],
    );
  }

  /// Un servicio no se va a realizar. Avisa de lo que no se ve venir: que con él se acaba
  /// la visita, o que ya estaba cobrado.
  Widget _dropPrompt(
    AppLocalizations l10n,
    TextTheme text,
    AgendaAppointment appointment,
    AppointmentService service,
  ) {
    return PanelPrompt(
      title: l10n.serviceDropTitle(service.serviceName),
      confirmLabel: l10n.serviceDropConfirm,
      onConfirm: _busy || _typedReason == null
          ? null
          : () => _drop(service, _typedReason ?? ''),
      onBack: _busy ? null : _back,
      children: [
        if (appointment.endsUnservedWithout(service)) ...[
          const SizedBox(height: 6),
          NoticeBanner(text: l10n.serviceDropEndsVisit, blocking: false),
        ] else
          Text(l10n.serviceDropWarning, style: text.bodyMedium),
        if (appointment.payment == PaymentStatus.paid) ...[
          const SizedBox(height: 8),
          NoticeBanner(text: l10n.serviceDropPaid, blocking: false),
        ],
        const SizedBox(height: 12),
        TextField(
          controller: _reason,
          maxLength: 500,
          // El botón se enciende en cuanto hay motivo.
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: l10n.serviceDropReason,
            counterText: '',
          ),
        ),
      ],
    );
  }

  /// Qué día y qué hora es ahora en el reloj de la sede; `null` si aún no se sabe.
  DateTime? _branchNow() {
    final agenda = ref.watch(agendaControllerProvider);
    final today = agenda.today;
    return today == null
        ? null
        : DateTime(
            today.year,
            today.month,
            today.day,
            0,
            agenda.nowMinute ?? 0,
          );
  }

  /// Hasta cuándo se le guarda el hueco a la espera del adelanto, o que el plazo ya
  /// venció, y cómo darle un día más: al vencer, la cita no se cancela sola.
  Widget _depositDeadline(AppLocalizations l10n, TextTheme text, DateTime due) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final now = _branchNow();
    final expired = now != null && !due.isAfter(now);
    final when = DateFormat.MMMMEEEEd(locale).format(due);
    final time = clockText(due.hour * 60 + due.minute);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (expired) ...[
                  StatusTag(
                    l10n.detailDepositOverdue,
                    tone: StatusTone.critical,
                  ),
                  const SizedBox(height: 6),
                ],
                Text(
                  expired
                      ? l10n.detailDepositExpired(when, time)
                      : l10n.detailDepositUntil(when, time),
                  style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
                ),
              ],
            ),
          ),
          if (widget.viewer.frontDesk && now != null)
            TextButton(
              onPressed: _busy
                  ? null
                  : () async {
                      setState(() {
                        _busy = true;
                        _failure = null;
                      });
                      // Un día más desde lo que quede de plazo, o desde ahora si venció.
                      final from = expired ? now : due;
                      _settle(
                        await _controller.extendDeposit(
                          widget.appointment.id,
                          from.add(const Duration(days: 1)),
                        ),
                      );
                    },
              child: Text(l10n.detailDepositExtend),
            ),
        ],
      ),
    );
  }

  static String _failureText(AppLocalizations l10n, AgendaFailure failure) =>
      switch (failure.reason) {
        AgendaFailureReason.unreachable => l10n.errorUnreachable,
        AgendaFailureReason.outdated => l10n.detailOutdated,
        AgendaFailureReason.alertsPending => l10n.alertsPending,
        AgendaFailureReason.wrongPin => l10n.errorWrongPin,
        AgendaFailureReason.pinLocked => l10n.errorPinLocked,
        AgendaFailureReason.centerSuspended => l10n.errorCenterSuspended,
        // Las fotos se hacen en su pantalla, que da su propio aviso.
        AgendaFailureReason.photosNotAuthorized ||
        AgendaFailureReason.unexpected => l10n.errorUnexpected,
      };

  static String _visitLabel(AppLocalizations l10n, VisitStatus visit) =>
      switch (visit) {
        VisitStatus.pendingDeposit => l10n.statePendingDeposit,
        VisitStatus.booked => l10n.stateBooked,
        VisitStatus.confirmed => l10n.stateConfirmed,
        VisitStatus.arrived => l10n.stateArrived,
        VisitStatus.inProgress => l10n.stateInProgress,
        VisitStatus.completed => l10n.stateDone,
      };

  static StatusTone _visitTone(VisitStatus visit) => switch (visit) {
    VisitStatus.pendingDeposit => StatusTone.attention,
    VisitStatus.booked => StatusTone.neutral,
    VisitStatus.confirmed => StatusTone.info,
    VisitStatus.arrived => StatusTone.highlight,
    VisitStatus.inProgress => StatusTone.active,
    VisitStatus.completed => StatusTone.positive,
  };

  /// Cómo va el pago. Sin pagar no pide nada mientras no se haya hecho ningún servicio;
  /// en cuanto hay alguno hecho, queda por cobrar.
  static Widget _paymentTag(
    AppLocalizations l10n,
    AgendaAppointment appointment,
  ) => switch (appointment.payment) {
    // Ya se le ha hecho algo y falta pagarlo, haya pagado el adelanto o no.
    PaymentStatus.unpaid || PaymentStatus.depositPaid
        when appointment.services.any(
          (service) => service.status == LineStatus.completed,
        ) =>
      StatusTag(l10n.stateToCharge, tone: StatusTone.attention),
    PaymentStatus.unpaid => StatusTag(
      l10n.paymentUnpaid,
      tone: StatusTone.neutral,
    ),
    PaymentStatus.depositPaid => StatusTag(
      l10n.paymentDepositPaid,
      tone: StatusTone.info,
    ),
    PaymentStatus.paid => StatusTag(
      l10n.paymentPaid,
      tone: StatusTone.positive,
    ),
  };
}

class _ServiceRow extends StatelessWidget {
  const _ServiceRow({
    required this.service,
    required this.currency,
    required this.consentMissing,
    required this.actions,
  });

  final AppointmentService service;
  final String currency;

  /// Lleva consentimiento y aún no está firmado en esta cita: no puede empezar.
  final bool consentMissing;

  /// Lo que se puede hacer con el servicio desde su fila; vacía si nada.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    // Sin la firma no puede empezar: eso es lo que pide, más que estar pendiente.
    final state = consentMissing
        ? StatusTag(l10n.serviceConsentMissing, tone: StatusTone.attention)
        : switch (service.status) {
            LineStatus.pending => StatusTag(
              l10n.stateServicePending,
              tone: StatusTone.neutral,
            ),
            LineStatus.inProgress => StatusTag(
              l10n.stateInProgress,
              tone: StatusTone.active,
            ),
            LineStatus.completed => StatusTag(
              l10n.stateServiceDone,
              tone: StatusTone.positive,
            ),
            LineStatus.notPerformed => StatusTag(
              l10n.stateNotPerformed,
              tone: StatusTone.inactive,
            ),
          };
    final room = service.roomName;
    final detail = [
      l10n.detailServiceAt(
        clockText(service.startMinute),
        service.professionalName,
      ),
      ?room,
    ].join(' · ');
    return Container(
      padding: EdgeInsets.fromLTRB(16, 12, 16, actions.isEmpty ? 12 : 4),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(16)),
        border: Border.fromBorderSide(BorderSide(color: AppColors.mist)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.serviceName,
                      style: text.titleMedium?.copyWith(fontSize: 15),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      detail,
                      style: text.bodySmall?.copyWith(color: AppColors.inkSoft),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    moneyText(service.price, currency),
                    style: text.bodyMedium?.copyWith(
                      color: AppColors.ink,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 4),
                  state,
                ],
              ),
            ],
          ),
          if (actions.isNotEmpty)
            Align(
              alignment: Alignment.centerRight,
              // Si no caben en una línea, bajan a la siguiente.
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 4,
                children: actions,
              ),
            ),
        ],
      ),
    );
  }
}
