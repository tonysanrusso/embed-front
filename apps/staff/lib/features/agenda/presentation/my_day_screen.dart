import '../domain/model/earlier_note.dart';
import '../application/agenda_ports.dart';

import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/client_words.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../core/ui/clock_text.dart';
import '../../../core/ui/money_text.dart';
import '../../../l10n/app_localizations.dart';
import '../application/agenda_controller.dart';
import '../application/visit_flow_providers.dart';
import '../domain/model/agenda_appointment.dart';
import '../domain/model/appointment_status.dart';
import '../domain/model/visit_action.dart';
import '../domain/model/agenda_failure.dart';
import '../domain/model/agenda_viewer.dart';
import '../domain/model/appointment_service.dart';
import '../domain/model/my_day.dart';
import 'session_task.dart';
import 'widgets/agenda_pulse.dart';
import 'widgets/appointment_panel.dart';
import 'widgets/visit_announcement.dart';

/// «Mi día»: el día de quien atiende. Sus servicios de hoy por hora, con lo que le toca
/// ahora arriba y, a un lado, lo que tiene pendiente.
///
/// Crece con lo que hace cada persona en el centro:
/// - quien solo atiende ve sus servicios y, si escribe en la ficha, lo que dejó por
///   escribir;
/// - cualquiera marca desde aquí la llegada de su siguiente clienta: para quien recibe
///   es el botón principal; para quien solo atiende, uno discreto;
/// - quien puede reservar tiene además «Atender ahora» y «Nueva cita»;
/// - quien tiene el permiso de cobrar ve lo que queda por cobrar de sus citas;
/// - quien lleva el mostrador ve lo que queda por cobrar en todo el centro y cómo está
///   la caja.
///
/// Lo demás no lo hace por su cuenta: cada servicio abre el detalle de su cita, el mismo
/// de la agenda, y lo pendiente abre el cierre de su sesión.
class MyDayScreen extends ConsumerStatefulWidget {
  const MyDayScreen({
    required this.active,
    required this.viewer,
    required this.writes,
    required this.onNewAppointment,
    required this.onAttendNow,
    required this.cash,
    required this.onMoveAppointment,
    required this.onHandOver,
    required this.onCompleteData,
    required this.onCharge,
    required this.onDepositLeft,
    required this.onSession,
    required this.onSchedule,
    super.key,
  });

  /// La pantalla está a la vista y con sesión. Mientras no, deja de consultar al servidor.
  final bool active;

  /// Quien tiene la sesión: el día es el suyo.
  final AgendaViewer viewer;

  /// Escribe en la ficha clínica: el centro la tiene y ella, permiso. Si no, no hay nada
  /// «por escribir» que enseñarle.
  final bool writes;

  /// Abre «Nueva cita», desde hoy; `null` si quien tiene la sesión no puede reservar.
  final VoidCallback? onNewAppointment;

  /// Abre «Atender ahora», para quien llega sin cita; `null` si no puede reservar.
  final VoidCallback? onAttendNow;

  /// La caja de un vistazo, que pone el marco de la app; `null` si quien mira no la
  /// lleva. [dayOver]: en el centro no queda nada por atender ni por cobrar hoy.
  final Widget Function({required bool dayOver})? cash;

  /// Abre «Mover la cita»; `null` si quien tiene la sesión no puede mover citas.
  final void Function(AgendaAppointment appointment, DateTime day)?
  onMoveAppointment;

  /// Pasa la tablet a la clienta de una cita para que haga lo que le toca.
  final ValueChanged<AgendaAppointment> onHandOver;

  /// Abre los datos de la clienta de una cita para completar los que le faltan.
  final ValueChanged<AgendaAppointment> onCompleteData;

  /// Abre el cobro de una cita; `null` si quien mira no cobra: ni lleva la caja ni tiene
  /// el permiso de cobrar sus citas.
  final ValueChanged<AgendaAppointment>? onCharge;

  /// Una cita con el adelanto pagado se ha cancelado, o su clienta no se ha presentado:
  /// hay que ver qué pasa con él. `null` si quien mira no lleva la caja.
  final ValueChanged<AgendaAppointment>? onDepositLeft;

  /// Abre, a pantalla completa, lo que se hace con la sesión de un servicio de una cita.
  final void Function(
    SessionTask task,
    AgendaAppointment appointment,
    AppointmentService service,
  )
  onSession;

  /// Abre su horario: qué días trabaja y cuándo libra.
  final VoidCallback onSchedule;

  @override
  ConsumerState<MyDayScreen> createState() => _MyDayScreenState();
}

class _MyDayScreenState extends ConsumerState<MyDayScreen> {
  /// El servicio de la nota de un día anterior que se está abriendo.
  String? _opening;

  /// No se ha podido traer el día de la nota que se quería abrir.
  bool _earlierFailed = false;

  /// La cita cuyo detalle está abierto; `null` si no hay ninguno.
  String? _openId;

  /// La cita cuya llegada se está marcando desde la tarjeta de «a continuación».
  String? _arriving;

  /// Por qué no se ha podido marcar esa llegada.
  AgendaFailure? _arriveFailure;

  /// Marca que ha llegado sin abrir su cita: es lo que más se repite en el día de quien
  /// atiende y recibe. Si era un error, se deshace desde la cita.
  Future<void> _arrive(AgendaAppointment appointment) async {
    setState(() {
      _arriving = appointment.id;
      _arriveFailure = null;
    });
    final result = await ref
        .read(agendaControllerProvider.notifier)
        .act(appointment.id, VisitAction.arrive);
    if (mounted) {
      setState(() {
        _arriving = null;
        _arriveFailure = result.failure;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    // El controlador de la agenda es quien pone al día las citas: sigue vivo mientras esta
    // pantalla exista.
    ref.listen(agendaControllerProvider, (_, _) {});
    final source = ref.watch(myDaySourceProvider);
    // Si no se pueden traer, «Mi día» sigue siendo lo de hoy.
    final earlier = ref.watch(earlierNotesProvider).value ?? const [];
    // Mientras se vuelve a pedir se sigue viendo lo que había.
    final loaded = source.value;
    final openId = _openId;
    final open = openId == null ? null : loaded?.day.appointment(openId);

    final Widget body;
    if (loaded == null) {
      body = Center(
        child: source.hasError
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    source.error is AgendaFailure &&
                            (source.error! as AgendaFailure).reason ==
                                AgendaFailureReason.unreachable
                        ? l10n.errorUnreachable
                        : l10n.myDayLoadError,
                    style: text.bodyLarge,
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: () => ref.invalidate(myDaySourceProvider),
                    child: Text(l10n.retry),
                  ),
                ],
              )
            : const CircularProgressIndicator(),
      );
    } else {
      final day = MyDay.of(
        day: loaded.day,
        flows: loaded.flows,
        viewer: widget.viewer,
      );
      final dayText = DateFormat.MMMMEEEEd(locale).format(loaded.today);
      // Lo que tiene pendiente, por prisa: la caja, quien se va sin pagar y lo que dejó
      // por escribir. Cada cosa, solo a quien le toca.
      final side = [
        ?widget.cash?.call(dayOver: loaded.day.over),
        if (widget.onCharge != null)
          ..._toCharge(l10n, text, [
            // Quien lleva la caja, las de todo el centro; quien cobra lo suyo, las suyas.
            for (final appointment in loaded.day.toCharge)
              if (widget.viewer.mayCharge(appointment)) appointment,
          ]),
        ..._toWrite(l10n, text, locale, day, earlier, loaded.today),
      ];
      for (var index = side.length - 1; index > 0; index--) {
        side.insert(index, const SizedBox(height: 22));
      }
      body = Padding(
        padding: const EdgeInsets.fromLTRB(40, 36, 40, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.sectionMyDay,
                        style: text.headlineMedium?.copyWith(fontSize: 32),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        day.services.isEmpty
                            ? dayText
                            : '$dayText · '
                                  '${l10n.agendaServices(day.services.length)}',
                        style: text.bodyLarge?.copyWith(
                          color: AppColors.inkSoft,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: widget.onSchedule,
                  style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
                  icon: const Icon(Icons.schedule, size: 20),
                  label: Text(l10n.myDaySchedule),
                ),
                // Cómo lleva el día, de un vistazo.
                if (day.services.isNotEmpty) ...[
                  const SizedBox(width: 20),
                  _DayProgress(done: day.performed, total: day.services.length),
                ],
                // Con el día vacío, reservar y atender se ofrecen en su sitio.
                if (day.services.isNotEmpty) ...[
                  if (widget.onAttendNow != null) ...[
                    const SizedBox(width: 24),
                    OutlinedButton(
                      onPressed: widget.onAttendNow,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                      ),
                      child: Text(l10n.walkInTitle),
                    ),
                  ],
                  if (widget.onNewAppointment != null) ...[
                    const SizedBox(width: 12),
                    OutlinedButton.icon(
                      onPressed: widget.onNewAppointment,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                      ),
                      icon: const Icon(Icons.add, size: 20),
                      label: Text(l10n.bookingTitle),
                    ),
                  ],
                ],
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: day.services.isEmpty
                        ? _EmptyDay(
                            onAttendNow: widget.onAttendNow,
                            onNewAppointment: widget.onNewAppointment,
                          )
                        : _services(l10n, text, day),
                  ),
                  if (side.isNotEmpty) ...[
                    const SizedBox(width: 28),
                    SizedBox(
                      width: 320,
                      child: ListView(
                        padding: const EdgeInsets.only(bottom: 32),
                        children: side,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
    }

    return AgendaPulse(
      active: widget.active,
      child: ColoredBox(
        color: AppColors.stone,
        child: Stack(
          children: [
            Positioned.fill(child: body),
            if (open != null && loaded != null)
              Positioned.fill(
                child: AppointmentPanel(
                  key: ValueKey(open.id),
                  appointment: open,
                  dayText: DateFormat.MMMMEEEEd(locale).format(loaded.today),
                  // «Mi día» es siempre el de hoy.
                  upcoming: false,
                  viewer: widget.viewer,
                  onClose: () => setState(() => _openId = null),
                  onDone: (action, outcome) {
                    announceVisit(context, action, outcome);
                    // La cita ya no está, pero su adelanto sigue cobrado.
                    if ((action == VisitAction.cancel ||
                            action == VisitAction.noShow) &&
                        open.payment == PaymentStatus.depositPaid) {
                      widget.onDepositLeft?.call(open);
                    }
                  },
                  onMove: switch (widget.onMoveAppointment) {
                    null => null,
                    final move => () => move(open, loaded.today),
                  },
                  onHandOver: () => widget.onHandOver(open),
                  onCompleteData: () => widget.onCompleteData(open),
                  onCharge: widget.onCharge == null
                      ? null
                      : () => widget.onCharge?.call(open),
                  onSession: (task, service) =>
                      widget.onSession(task, open, service),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Lo que toca ahora —o lo siguiente, si no toca nada— y, debajo, el día entero por
  /// hora.
  Widget _services(AppLocalizations l10n, TextTheme text, MyDay day) {
    final now = day.now;
    final next = day.next;
    // La hora de la sede, que la agenda pone al día sola: con ella se dice lo que va con
    // retraso.
    final clock = ref.watch(
      agendaControllerProvider.select((agenda) => agenda.nowMinute),
    );
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        if (now != null) ...[
          _NowCard(
            service: now,
            label: _momentText(l10n, now, clock),
            tone: _toneOf(now, clock),
            onOpen: () => setState(() => _openId = now.appointment.id),
          ),
          const SizedBox(height: 22),
        ] else if (next != null) ...[
          if (_arriveFailure case final failure?) ...[
            NoticeBanner(text: _arriveFailureText(l10n, failure)),
            const SizedBox(height: 12),
          ],
          _NextCard(
            service: next,
            label: _momentText(l10n, next, clock),
            tone: _toneOf(next, clock),
            onOpen: () => setState(() => _openId = next.appointment.id),
            // La llegada se marca sin abrir la cita. Para quien recibe es lo suyo; quien
            // solo atiende la marca cuando no hay nadie en recepción.
            onArrive:
                next.moment == MyServiceMoment.expected &&
                    next.appointment.canArrive
                ? () => _arrive(next.appointment)
                : null,
            arriving: _arriving == next.appointment.id,
            receives: widget.viewer.frontDesk,
          ),
          const SizedBox(height: 22),
        ],
        Text(l10n.myDayList, style: text.labelSmall),
        const SizedBox(height: 10),
        // Una sola pieza con su línea del día: se lee de arriba abajo, como la mañana.
        Material(
          color: AppColors.white,
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final (index, service) in day.services.indexed)
                _ServiceRow(
                  service: service,
                  state: _momentText(l10n, service, clock),
                  tone: _toneOf(service, clock),
                  first: index == 0,
                  last: index == day.services.length - 1,
                  onOpen: () =>
                      setState(() => _openId = service.appointment.id),
                ),
            ],
          ),
        ),
      ],
    );
  }

  /// Abre la nota de un día anterior: trae la agenda de ese día para dar con su cita.
  Future<void> _openEarlier(EarlierNote note) async {
    setState(() {
      _opening = note.lineId;
      _earlierFailed = false;
    });
    try {
      final day = await ref.read(agendaGatewayProvider).loadDay(note.day);
      final appointment = day.appointment(note.appointmentId);
      final service = appointment?.services
          .where((service) => service.lineId == note.lineId)
          .firstOrNull;
      if (!mounted) {
        return;
      }
      if (appointment == null || service == null) {
        // Ya no está como se dijo: se vuelve a preguntar qué queda.
        ref.invalidate(earlierNotesProvider);
      } else {
        widget.onSession(SessionTask.close, appointment, service);
      }
    } on AgendaFailure {
      if (mounted) {
        setState(() => _earlierFailed = true);
      }
    } finally {
      if (mounted) {
        setState(() => _opening = null);
      }
    }
  }

  /// Quien ha terminado y aún no ha pagado, de las que quien mira puede cobrar. Nada, si
  /// no hay nadie.
  List<Widget> _toCharge(
    AppLocalizations l10n,
    TextTheme text,
    List<AgendaAppointment> unpaid,
  ) {
    if (unpaid.isEmpty) {
      return const [];
    }
    return [
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.nowToCharge, style: text.labelSmall),
          for (final appointment in unpaid)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Material(
                color: AppColors.white,
                borderRadius: const BorderRadius.all(Radius.circular(16)),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => setState(() => _openId = appointment.id),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Expanded(
                              child: Text(
                                appointment.clientName ??
                                    l10n.agendaWalkIn(
                                      ClientWords.of(context).singularTitle,
                                    ),
                                style: text.titleMedium,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              moneyText(appointment.due, appointment.currency),
                              style: text.titleMedium?.copyWith(
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          [
                            clockText(appointment.span.start),
                            for (final service in appointment.services)
                              if (service.status == LineStatus.completed)
                                service.serviceName,
                          ].join(' · '),
                          style: text.bodyMedium?.copyWith(
                            color: AppColors.inkMuted,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: () => widget.onCharge?.call(appointment),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 48),
                          ),
                          child: Text(l10n.detailCharge),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ];
  }

  /// Lo que dejó para después al finalizar: notas y fotos de después. Y, debajo, las notas
  /// de días anteriores que siguen sin escribir. Nada, si quien mira no escribe en la
  /// ficha y no tiene nada pendiente de antes.
  List<Widget> _toWrite(
    AppLocalizations l10n,
    TextTheme text,
    String locale,
    MyDay day,
    List<EarlierNote> earlier,
    DateTime today,
  ) {
    final pending = day.toWrite;
    if (pending.isEmpty &&
        earlier.isEmpty &&
        !(widget.writes && day.services.isNotEmpty)) {
      return const [];
    }
    return [
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.myDayToWrite, style: text.labelSmall),
          const SizedBox(height: 10),
          if (pending.isEmpty && earlier.isEmpty)
            _Card(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    size: 22,
                    color: AppColors.success,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    l10n.myDayNothingToWrite,
                    style: text.bodyLarge?.copyWith(color: AppColors.inkSoft),
                  ),
                ],
              ),
            ),
          for (final service in pending)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _Card(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      service.appointment.clientName ??
                          l10n.agendaWalkIn(
                            ClientWords.of(context).singularTitle,
                          ),
                      style: text.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${clockText(service.service.startMinute)} · '
                      '${service.service.serviceName}',
                      style: text.bodyMedium?.copyWith(
                        color: AppColors.inkMuted,
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () => widget.onSession(
                        SessionTask.close,
                        service.appointment,
                        service.service,
                      ),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                      ),
                      child: Text(
                        service.notesPending
                            ? l10n.serviceNotes
                            : l10n.servicePhotosAfter,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (earlier.isNotEmpty) ...[
            if (pending.isNotEmpty) const SizedBox(height: 14),
            Text(l10n.myDayEarlier, style: text.labelSmall),
            const SizedBox(height: 10),
            if (_earlierFailed) ...[
              NoticeBanner(text: l10n.agendaLoadError),
              const SizedBox(height: 10),
            ],
          ],
          for (final note in earlier)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _Card(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      note.clientName ??
                          l10n.agendaWalkIn(
                            ClientWords.of(context).singularTitle,
                          ),
                      style: text.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${_earlierDay(l10n, locale, note.day, today)} · '
                      '${note.serviceName}',
                      style: text.bodyMedium?.copyWith(
                        color: AppColors.warning,
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: _opening == null
                          ? () => _openEarlier(note)
                          : null,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                      ),
                      child: Text(l10n.serviceNotes),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    ];
  }

  static String _arriveFailureText(
    AppLocalizations l10n,
    AgendaFailure failure,
  ) => switch (failure.reason) {
    AgendaFailureReason.unreachable => l10n.errorUnreachable,
    AgendaFailureReason.outdated => l10n.detailOutdated,
    AgendaFailureReason.centerSuspended => l10n.errorCenterSuspended,
    _ => l10n.errorUnexpected,
  };

  /// «Ayer», o el día con su fecha: «lun, 16 nov».
  static String _earlierDay(
    AppLocalizations l10n,
    String locale,
    DateTime day,
    DateTime today,
  ) =>
      DateTime.utc(
            today.year,
            today.month,
            today.day,
          ).difference(DateTime.utc(day.year, day.month, day.day)).inDays ==
          1
      ? l10n.myDayYesterday
      : DateFormat.MMMEd(locale).format(day);

  /// Cómo va ese servicio. Si a esa hora va con retraso, eso es lo que se dice: la clienta
  /// que no llega, o el servicio que se alarga.
  static String _momentText(
    AppLocalizations l10n,
    MyService service,
    int? clock,
  ) => switch (clock == null ? null : service.delayAt(clock)) {
    (kind: MyDelayKind.late, :final minutes) => l10n.myMomentLate(minutes),
    (kind: MyDelayKind.overrun, :final minutes) => l10n.myMomentOverrun(
      minutes,
    ),
    null => _plainMoment(l10n, service),
  };

  static String _plainMoment(AppLocalizations l10n, MyService service) =>
      switch (service.moment) {
        MyServiceMoment.expected => l10n.myMomentExpected,
        MyServiceMoment.inReception => l10n.myMomentInReception,
        MyServiceMoment.ready => l10n.myMomentReady,
        MyServiceMoment.inProgress => l10n.myMomentInProgress,
        MyServiceMoment.toCharge => l10n.stateToCharge,
        MyServiceMoment.toWrite =>
          service.notesPending
              ? l10n.myMomentNotesPending
              : l10n.myMomentPhotosPending,
        MyServiceMoment.done => l10n.myMomentDone,
        MyServiceMoment.dropped => l10n.myMomentDropped,
      };

  /// Qué significa cada momento: lo que pide algo se distingue de lo que no. Lo que va
  /// con retraso pide atención, esté como esté.
  static StatusTone _toneOf(MyService service, int? clock) =>
      clock != null && service.delayAt(clock) != null
      ? StatusTone.attention
      : _momentTone(service.moment);

  static StatusTone _momentTone(MyServiceMoment moment) => switch (moment) {
    MyServiceMoment.expected => StatusTone.neutral,
    MyServiceMoment.inReception ||
    MyServiceMoment.toCharge ||
    MyServiceMoment.toWrite => StatusTone.attention,
    MyServiceMoment.ready => StatusTone.highlight,
    MyServiceMoment.inProgress => StatusTone.active,
    MyServiceMoment.done => StatusTone.positive,
    MyServiceMoment.dropped => StatusTone.inactive,
  };
}

/// Una superficie blanca sobre el fondo de la pantalla.
class _Card extends StatelessWidget {
  const _Card({required this.child, required this.padding});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: const BorderRadius.all(Radius.circular(16)),
      child: Padding(padding: padding, child: child),
    );
  }
}

/// Lo que se dice de un servicio bajo el nombre de su clienta: a qué hora, qué y dónde.
String _serviceLine(MyService service, {bool withTime = true}) => [
  if (withTime) clockText(service.service.startMinute),
  service.service.serviceName,
  ?service.service.roomName,
].join(' · ');

/// Cómo lleva el día: cuántos de sus servicios ha hecho ya.
class _DayProgress extends StatelessWidget {
  const _DayProgress({required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return SizedBox(
      width: 200,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            l10n.myDayProgress(done, total),
            style: text.bodyMedium?.copyWith(color: AppColors.inkSoft),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: const BorderRadius.all(Radius.circular(3)),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : done / total,
              minHeight: 6,
              backgroundColor: AppColors.mist,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}

/// Un día sin citas: se dice con calma, no con una pantalla en blanco. A quien puede
/// reservar se le ofrece aquí lo que haría: atender a quien entre sin cita, o dar una.
class _EmptyDay extends StatelessWidget {
  const _EmptyDay({required this.onAttendNow, required this.onNewAppointment});

  final VoidCallback? onAttendNow;
  final VoidCallback? onNewAppointment;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Align(
      alignment: Alignment.topCenter,
      child: _Card(
        padding: const EdgeInsets.fromLTRB(32, 48, 32, 48),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: AppColors.accentSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.wb_sunny_outlined,
                  size: 30,
                  color: AppColors.accent,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                l10n.myDayEmpty,
                style: text.headlineMedium?.copyWith(fontSize: 24),
              ),
              const SizedBox(height: 6),
              Text(
                onAttendNow == null
                    ? l10n.myDayEmptyHint
                    : l10n.myDayEmptyHintBooking,
                style: text.bodyLarge?.copyWith(color: AppColors.inkMuted),
              ),
              if (onAttendNow != null || onNewAppointment != null) ...[
                const SizedBox(height: 24),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (onAttendNow != null)
                      FilledButton(
                        onPressed: onAttendNow,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 56),
                          padding: const EdgeInsets.symmetric(horizontal: 32),
                        ),
                        child: Text(l10n.walkInTitle),
                      ),
                    if (onAttendNow != null && onNewAppointment != null)
                      const SizedBox(width: 12),
                    if (onNewAppointment != null)
                      OutlinedButton.icon(
                        onPressed: onNewAppointment,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 56),
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                        ),
                        icon: const Icon(Icons.add, size: 20),
                        label: Text(l10n.bookingTitle),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// El servicio que le toca ahora, con su cita a un toque. Es lo único oscuro de la
/// pantalla: se ve antes que nada.
class _NowCard extends StatelessWidget {
  const _NowCard({
    required this.service,
    required this.label,
    required this.tone,
    required this.onOpen,
  });

  final MyService service;
  final String label;
  final StatusTone tone;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Material(
      color: AppColors.graphite,
      borderRadius: const BorderRadius.all(Radius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(28, 26, 28, 26),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StatusTag(label, tone: tone),
                  const SizedBox(height: 12),
                  Text(
                    service.appointment.clientName ??
                        l10n.agendaWalkIn(
                          ClientWords.of(context).singularTitle,
                        ),
                    style: text.headlineMedium?.copyWith(
                      fontSize: 30,
                      color: AppColors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _serviceLine(service),
                    style: text.bodyLarge?.copyWith(
                      color: AppColors.onGraphiteMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 24),
            FilledButton(
              onPressed: onOpen,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.white,
                foregroundColor: AppColors.ink,
                minimumSize: const Size(0, 64),
                padding: const EdgeInsets.symmetric(horizontal: 36),
              ),
              child: Text(l10n.myDayOpen),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lo siguiente, cuando ahora no le toca nada: más ligera que la de «ahora», porque
/// todavía no pide nada.
class _NextCard extends StatelessWidget {
  const _NextCard({
    required this.service,
    required this.label,
    required this.tone,
    required this.onOpen,
    required this.onArrive,
    required this.arriving,
    required this.receives,
  });

  final MyService service;
  final String label;
  final StatusTone tone;
  final VoidCallback onOpen;

  /// Marca que ha llegado; `null` si aún no puede llegar (le falta el adelanto).
  final VoidCallback? onArrive;

  /// Se está marcando su llegada.
  final bool arriving;

  /// Quien mira lleva la recepción: marcar la llegada es lo que le toca, y va destacado.
  /// A quien solo atiende se le ofrece sin destacar.
  final bool receives;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final onArrive = this.onArrive;
    return _Card(
      padding: const EdgeInsets.fromLTRB(28, 22, 28, 22),
      child: Row(
        children: [
          Text(
            clockText(service.service.startMinute),
            style: text.headlineMedium?.copyWith(
              fontSize: 34,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(l10n.myDayNext, style: text.labelSmall),
                    const SizedBox(width: 12),
                    StatusTag(label, tone: tone),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  service.appointment.clientName ??
                      l10n.agendaWalkIn(ClientWords.of(context).singularTitle),
                  style: text.headlineMedium?.copyWith(fontSize: 24),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  _serviceLine(service, withTime: false),
                  style: text.bodyLarge?.copyWith(color: AppColors.inkSoft),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 24),
          // Con la llegada a un toque, abrir la cita pasa a segundo plano.
          if (onArrive == null)
            OutlinedButton(onPressed: onOpen, child: Text(l10n.myDayOpen))
          else ...[
            TextButton(onPressed: onOpen, child: Text(l10n.myDayOpen)),
            const SizedBox(width: 8),
            if (receives)
              FilledButton(
                onPressed: arriving ? null : onArrive,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 56),
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                ),
                child: Text(l10n.detailArrived),
              )
            else
              OutlinedButton(
                onPressed: arriving ? null : onArrive,
                child: Text(l10n.detailArrived),
              ),
          ],
        ],
      ),
    );
  }
}

/// Un servicio en la línea del día: a qué hora, a quién, qué, y cómo va.
class _ServiceRow extends StatelessWidget {
  const _ServiceRow({
    required this.service,
    required this.state,
    required this.tone,
    required this.first,
    required this.last,
    required this.onOpen,
  });

  final MyService service;
  final String state;
  final StatusTone tone;

  /// Es el primero o el último del día: la línea no sigue por ese lado.
  final bool first;
  final bool last;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final moment = service.moment;
    // Lo que ya pasó se lee más apagado que lo que queda.
    final past =
        moment == MyServiceMoment.done || moment == MyServiceMoment.dropped;
    // Por cobrar no es pasado: aún pide algo.
    // El punto dice lo mismo que la etiqueta: lleno si ya se hizo o está en marcha, hueco
    // si aún no ha empezado.
    final filled =
        moment == MyServiceMoment.done ||
        moment == MyServiceMoment.toCharge ||
        moment == MyServiceMoment.toWrite ||
        moment == MyServiceMoment.inProgress;
    final dot = switch (moment) {
      MyServiceMoment.done => AppColors.success,
      MyServiceMoment.toCharge ||
      MyServiceMoment.toWrite ||
      MyServiceMoment.inReception => AppColors.warning,
      MyServiceMoment.inProgress || MyServiceMoment.ready => AppColors.accent,
      MyServiceMoment.expected || MyServiceMoment.dropped => AppColors.line,
    };
    Widget rail({required bool visible}) => Expanded(
      child: Container(
        width: 2,
        color: visible ? AppColors.mist : AppColors.white,
      ),
    );
    return InkWell(
      onTap: onOpen,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(width: 20),
            SizedBox(
              width: 58,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  clockText(service.service.startMinute),
                  style: text.headlineMedium?.copyWith(
                    fontSize: 19,
                    color: past ? AppColors.inkMuted : AppColors.ink,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 14,
              child: Column(
                children: [
                  rail(visible: !first),
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: filled ? dot : AppColors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: dot, width: 2),
                    ),
                  ),
                  rail(visible: !last),
                ],
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      service.appointment.clientName ??
                          l10n.agendaWalkIn(
                            ClientWords.of(context).singularTitle,
                          ),
                      style: text.titleMedium?.copyWith(
                        color: past ? AppColors.inkSoft : AppColors.ink,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _serviceLine(service, withTime: false),
                      style: text.bodyMedium?.copyWith(
                        color: AppColors.inkMuted,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 16),
            Center(child: StatusTag(state, tone: tone)),
            const SizedBox(width: 6),
            const Center(
              child: Icon(Icons.chevron_right, color: AppColors.inkMuted),
            ),
            const SizedBox(width: 12),
          ],
        ),
      ),
    );
  }
}
