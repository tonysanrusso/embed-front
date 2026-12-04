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

/// «Mi día»: lo primero que ve una profesional al entrar. Sus servicios de hoy por hora,
/// con lo que le toca ahora arriba y, a un lado, lo que dejó por escribir.
///
/// No hace nada por su cuenta: cada servicio abre el detalle de su cita, el mismo de la
/// agenda, y lo pendiente abre el cierre de su sesión.
class MyDayScreen extends ConsumerStatefulWidget {
  const MyDayScreen({
    required this.active,
    required this.viewer,
    required this.onMoveAppointment,
    required this.onHandOver,
    required this.onCompleteData,
    required this.onCharge,
    required this.onDepositLeft,
    required this.onSession,
    super.key,
  });

  /// La pantalla está a la vista y con sesión. Mientras no, deja de consultar al servidor.
  final bool active;

  /// Quien tiene la sesión: el día es el suyo.
  final AgendaViewer viewer;

  /// Abre «Mover la cita»; `null` si quien tiene la sesión no puede mover citas.
  final void Function(AgendaAppointment appointment, DateTime day)?
  onMoveAppointment;

  /// Pasa la tablet a la clienta de una cita para que haga lo que le toca.
  final ValueChanged<AgendaAppointment> onHandOver;

  /// Abre los datos de la clienta de una cita para completar los que le faltan.
  final ValueChanged<AgendaAppointment> onCompleteData;

  /// Abre el cobro de una cita; `null` si quien mira no lleva la caja.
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
                // Cómo lleva el día, de un vistazo.
                if (day.services.isNotEmpty)
                  _DayProgress(done: day.performed, total: day.services.length),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: day.services.isEmpty
                        ? const _EmptyDay()
                        : _services(l10n, text, day),
                  ),
                  // Un día sin citas no tiene nada por escribir, salvo lo de antes.
                  if (day.services.isNotEmpty || earlier.isNotEmpty) ...[
                    const SizedBox(width: 28),
                    SizedBox(
                      width: 320,
                      child: _toWrite(
                        l10n,
                        text,
                        locale,
                        day,
                        earlier,
                        loaded.today,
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
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        if (now != null) ...[
          _NowCard(
            service: now,
            label: _momentText(l10n, now),
            tone: _momentTone(now.moment),
            onOpen: () => setState(() => _openId = now.appointment.id),
          ),
          const SizedBox(height: 22),
        ] else if (next != null) ...[
          _NextCard(
            service: next,
            label: _momentText(l10n, next),
            tone: _momentTone(next.moment),
            onOpen: () => setState(() => _openId = next.appointment.id),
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
                  state: _momentText(l10n, service),
                  tone: _momentTone(service.moment),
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

  /// Lo que dejó para después al finalizar: notas y fotos de después. Y, debajo, las notas
  /// de días anteriores que siguen sin escribir.
  Widget _toWrite(
    AppLocalizations l10n,
    TextTheme text,
    String locale,
    MyDay day,
    List<EarlierNote> earlier,
    DateTime today,
  ) {
    final pending = day.toWrite;
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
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
                    style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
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
                    style: text.bodyMedium?.copyWith(color: AppColors.warning),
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
    );
  }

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

  static String _momentText(AppLocalizations l10n, MyService service) =>
      switch (service.moment) {
        MyServiceMoment.expected => l10n.myMomentExpected,
        MyServiceMoment.inReception => l10n.myMomentInReception,
        MyServiceMoment.ready => l10n.myMomentReady,
        MyServiceMoment.inProgress => l10n.myMomentInProgress,
        MyServiceMoment.toWrite =>
          service.notesPending
              ? l10n.myMomentNotesPending
              : l10n.myMomentPhotosPending,
        MyServiceMoment.done => l10n.myMomentDone,
        MyServiceMoment.dropped => l10n.myMomentDropped,
      };

  /// Qué significa cada momento: lo que pide algo se distingue de lo que no.
  static StatusTone _momentTone(MyServiceMoment moment) => switch (moment) {
    MyServiceMoment.expected => StatusTone.neutral,
    MyServiceMoment.inReception ||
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

/// Un día sin citas: se dice con calma, no con una pantalla en blanco.
class _EmptyDay extends StatelessWidget {
  const _EmptyDay();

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
                l10n.myDayEmptyHint,
                style: text.bodyLarge?.copyWith(color: AppColors.inkMuted),
              ),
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
  });

  final MyService service;
  final String label;
  final StatusTone tone;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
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
          OutlinedButton(onPressed: onOpen, child: Text(l10n.myDayOpen)),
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
    // El punto dice lo mismo que la etiqueta: lleno si ya se hizo o está en marcha, hueco
    // si aún no ha empezado.
    final filled =
        moment == MyServiceMoment.done ||
        moment == MyServiceMoment.toWrite ||
        moment == MyServiceMoment.inProgress;
    final dot = switch (moment) {
      MyServiceMoment.done => AppColors.success,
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
