import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../l10n/app_localizations.dart';
import '../application/agenda_controller.dart';
import '../application/agenda_state.dart';
import '../domain/model/agenda_appointment.dart';
import '../domain/model/appointment_status.dart';
import '../domain/model/visit_action.dart';
import '../domain/model/agenda_day.dart';
import '../domain/model/agenda_failure.dart';
import '../domain/model/agenda_viewer.dart';
import '../domain/model/appointment_service.dart';
import 'session_task.dart';
import 'widgets/now_strip.dart';
import 'widgets/agenda_pulse.dart';
import 'widgets/appointment_panel.dart';
import 'widgets/block_panel.dart';
import 'widgets/free_slot_panel.dart';
import 'widgets/offline_banner.dart';
import 'widgets/day_grid.dart';
import 'widgets/day_notice.dart';
import 'widgets/visit_announcement.dart';

/// La agenda del día, por profesional. Se pone al día sola cuando otra tablet cambia algo.
class AgendaScreen extends ConsumerStatefulWidget {
  const AgendaScreen({
    required this.active,
    required this.viewer,
    required this.onNewAppointment,
    required this.onBookAt,
    required this.onAttendNow,
    required this.onWaitlist,
    required this.onSlotFreed,
    required this.onMoveAppointment,
    required this.onHandOver,
    required this.onCompleteData,
    required this.onCharge,
    required this.onDepositLeft,
    required this.onSession,
    super.key,
  });

  /// Quien tiene la sesión: de ello depende lo que puede hacer con cada cita.
  final AgendaViewer viewer;

  /// La pantalla está a la vista y con sesión. Mientras no, deja de consultar al servidor.
  final bool active;

  /// Abre «Nueva cita»; `null` si quien tiene la sesión no puede reservar.
  final VoidCallback? onNewAppointment;

  /// Abre «Nueva cita» desde un rato libre del día que se ve, con esa profesional y esa
  /// hora ya puestas; `null` si quien tiene la sesión no puede reservar.
  final void Function(String professionalId, int minute)? onBookAt;

  /// Abre «Atender ahora», para quien llega sin cita; `null` si no puede reservar.
  final VoidCallback? onAttendNow;

  /// Abre la lista de espera; `null` si quien tiene la sesión no la lleva.
  final VoidCallback? onWaitlist;

  /// Se ha cancelado esa cita de ese día y ha dejado un hueco.
  final void Function(AgendaAppointment appointment, DateTime day) onSlotFreed;

  /// Abre «Mover la cita» para una cita del día que se ve; `null` si quien tiene la sesión
  /// no puede mover citas.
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

  /// Abre, a pantalla completa, lo que se hace con la sesión de un servicio de una cita:
  /// sus fotos de antes, su cierre o su consentimiento en papel.
  final void Function(
    SessionTask task,
    AgendaAppointment appointment,
    AppointmentService service,
  )
  onSession;

  @override
  ConsumerState<AgendaScreen> createState() => _AgendaScreenState();
}

class _AgendaScreenState extends ConsumerState<AgendaScreen> {
  /// La cita cuyo detalle está abierto; `null` si no hay ninguno.
  String? _openId;

  /// El bloqueo que se está poniendo o mirando: de quién y, o a qué hora empieza el
  /// nuevo, o cuál es el que ya está.
  ({String professionalId, int? startMinute, String? blockId})? _block;

  /// El rato libre que se ha tocado, mientras se elige qué hacer con él.
  ({String professionalId, int minute})? _free;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(agendaControllerProvider);
    final day = state.day;
    final openId = _openId;
    // Si la cita abierta ya no está en el día (se canceló o se llevó a otro), su panel
    // se cierra solo.
    final open = openId == null ? null : state.schedule?.appointment(openId);
    final schedule = state.schedule;
    final blocking = _block;
    // Lo mismo con un bloqueo: si su profesional o él ya no están, se cierra.
    final blockColumn = blocking == null
        ? null
        : schedule?.columns
              .where(
                (column) => column.professional.id == blocking.professionalId,
              )
              .firstOrNull;
    final openBlock = blocking?.blockId == null
        ? null
        : blockColumn?.blocks
              .where((block) => block.id == blocking?.blockId)
              .firstOrNull;
    final free = _free;
    final freeColumn = free == null
        ? null
        : schedule?.columns
              .where((column) => column.professional.id == free.professionalId)
              .firstOrNull;
    final bookAt = widget.onBookAt;
    return AgendaPulse(
      active: widget.active,
      child: ColoredBox(
        color: AppColors.white,
        child: Stack(
          children: [
            Column(
              children: [
                _DayBar(
                  state: state,
                  onNewAppointment: widget.onNewAppointment,
                  onAttendNow: widget.onAttendNow,
                  onWaitlist: widget.onWaitlist,
                ),
                const OfflineBanner(),
                // A recepción, hoy: quién espera y a quién le falta pagar.
                if (schedule != null &&
                    state.showingToday &&
                    widget.viewer.frontDesk &&
                    (schedule.waiting.isNotEmpty ||
                        schedule.toCharge.isNotEmpty))
                  NowStrip(
                    waiting: schedule.waiting,
                    toCharge: schedule.toCharge,
                    onOpen: (appointmentId) =>
                        setState(() => _openId = appointmentId),
                  ),
                Expanded(child: _body(context, state)),
              ],
            ),
            if (blocking != null &&
                blockColumn != null &&
                schedule != null &&
                day != null &&
                (blocking.startMinute != null || openBlock != null))
              Positioned.fill(
                child: BlockPanel(
                  key: ValueKey(blocking),
                  column: blockColumn,
                  dayText: DateFormat.MMMMEEEEd(
                    Localizations.localeOf(context).toLanguageTag(),
                  ).format(day),
                  daySpan: schedule.visibleSpan,
                  block: openBlock,
                  startMinute: blocking.startMinute,
                  onClose: () => setState(() => _block = null),
                ),
              ),
            if (free != null &&
                freeColumn != null &&
                day != null &&
                bookAt != null)
              Positioned.fill(
                child: FreeSlotPanel(
                  professionalName: freeColumn.professional.fullName,
                  dayText: DateFormat.MMMMEEEEd(
                    Localizations.localeOf(context).toLanguageTag(),
                  ).format(day),
                  minute: free.minute,
                  onBook: () {
                    setState(() => _free = null);
                    bookAt(free.professionalId, free.minute);
                  },
                  onBlock: () => setState(() {
                    _free = null;
                    _block = (
                      professionalId: free.professionalId,
                      startMinute: free.minute,
                      blockId: null,
                    );
                  }),
                  onClose: () => setState(() => _free = null),
                ),
              ),
            if (open != null && day != null)
              Positioned.fill(
                child: AppointmentPanel(
                  key: ValueKey(open.id),
                  appointment: open,
                  dayText: DateFormat.MMMMEEEEd(
                    Localizations.localeOf(context).toLanguageTag(),
                  ).format(day),
                  upcoming: state.today?.isBefore(day) ?? false,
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
                    // El hueco que deja puede servirle a quien espera uno.
                    if (action == VisitAction.cancel) {
                      widget.onSlotFreed(open, day);
                    }
                  },
                  onMove: switch (widget.onMoveAppointment) {
                    null => null,
                    final move => () => move(open, day),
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

  Widget _body(BuildContext context, AgendaState state) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final schedule = state.schedule;
    final failure = state.failure;
    if (failure != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              failure.reason == AgendaFailureReason.unreachable
                  ? l10n.errorUnreachable
                  : l10n.agendaLoadError,
              style: text.bodyLarge,
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: ref.read(agendaControllerProvider.notifier).retry,
              child: Text(l10n.retry),
            ),
          ],
        ),
      );
    }
    if (schedule == null) {
      return const Center(child: CircularProgressIndicator());
    }
    // Lo que ese día tenga de particular: un cierre, un feriado, un horario propio.
    final notice = dayNotice(l10n, schedule.opening);
    if (schedule.columns.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (notice != null)
                Text(
                  notice,
                  style: text.bodyLarge,
                  textAlign: TextAlign.center,
                ),
              // Abre, pero nadie tiene turno: se dicen las dos cosas.
              if (schedule.opening.open) ...[
                if (notice != null) const SizedBox(height: 8),
                Text(l10n.agendaEmpty, style: text.bodyLarge),
              ],
            ],
          ),
        ),
      );
    }
    final grid = _grid(state, schedule);
    if (notice == null) {
      return grid;
    }
    // Hay citas o turnos en un día así: se siguen viendo, con el aviso encima.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DayNoticeStrip(text: notice),
        Expanded(child: grid),
      ],
    );
  }

  Widget _grid(AgendaState state, AgendaDay schedule) {
    return DayGrid(
      schedule: schedule,
      nowMinute: state.showingToday ? state.nowMinute : null,
      onOpen: (appointmentId) => setState(() => _openId = appointmentId),
      // En un rato libre se reserva o se bloquea. Bloquear es cosa de recepción y de
      // administración: quien solo puede reservar va derecho a la cita.
      onTapFree: switch ((widget.onBookAt, widget.viewer.frontDesk)) {
        (null, false) => null,
        (null, true) => (column, minute) => setState(() {
          _block = (
            professionalId: column.professional.id,
            startMinute: minute,
            blockId: null,
          );
        }),
        (final bookAt?, false) => (column, minute) => bookAt(
          column.professional.id,
          minute,
        ),
        (_?, true) => (column, minute) => setState(() {
          _free = (professionalId: column.professional.id, minute: minute);
        }),
      },
      onTapBlock: widget.viewer.frontDesk
          ? (column, block) => setState(() {
              _block = (
                professionalId: column.professional.id,
                startMinute: null,
                blockId: block.id,
              );
            })
          : null,
    );
  }
}

/// Barra superior: el día que se ve, cómo moverse a otro y la acción principal.
class _DayBar extends ConsumerWidget {
  const _DayBar({
    required this.state,
    required this.onNewAppointment,
    required this.onAttendNow,
    required this.onWaitlist,
  });

  final AgendaState state;
  final VoidCallback? onNewAppointment;
  final VoidCallback? onAttendNow;
  final VoidCallback? onWaitlist;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(agendaControllerProvider.notifier);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final day = state.day;
    return Container(
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.mist)),
      ),
      child: Row(
        children: [
          IconButton.outlined(
            onPressed: day == null ? null : controller.showPreviousDay,
            tooltip: l10n.agendaPreviousDay,
            icon: const Icon(Icons.chevron_left),
          ),
          const SizedBox(width: 8),
          IconButton.outlined(
            onPressed: day == null ? null : controller.showNextDay,
            tooltip: l10n.agendaNextDay,
            icon: const Icon(Icons.chevron_right),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              day == null ? '' : DateFormat.MMMMEEEEd(locale).format(day),
              style: Theme.of(context).textTheme.headlineMedium
                  ?.copyWith(fontSize: 22),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (day != null && !state.showingToday)
            OutlinedButton(
              onPressed: controller.showToday,
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
              child: Text(l10n.agendaToday),
            ),
          if (onWaitlist != null) ...[
            const SizedBox(width: 12),
            OutlinedButton(
              onPressed: onWaitlist,
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
              child: Text(l10n.waitlistTitle),
            ),
          ],
          if (onAttendNow != null) ...[
            const SizedBox(width: 12),
            OutlinedButton(
              onPressed: day == null ? null : onAttendNow,
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
              child: Text(l10n.walkInTitle),
            ),
          ],
          if (onNewAppointment != null) ...[
            const SizedBox(width: 12),
            FilledButton.icon(
              onPressed: day == null ? null : onNewAppointment,
              style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
              icon: const Icon(Icons.add, size: 20),
              label: Text(l10n.bookingTitle),
            ),
          ],
        ],
      ),
    );
  }
}
