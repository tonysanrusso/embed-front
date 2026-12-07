import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../core/ui/widgets/initials_avatar.dart';
import '../../../core/ui/widgets/segments.dart';
import '../../../l10n/app_localizations.dart';
import '../application/agenda_controller.dart';
import '../application/agenda_state.dart';
import '../application/agenda_week_provider.dart';
import '../domain/model/agenda_appointment.dart';
import '../domain/model/appointment_status.dart';
import '../domain/model/visit_action.dart';
import '../domain/model/agenda_day.dart';
import '../domain/model/agenda_failure.dart';
import '../domain/model/agenda_viewer.dart';
import '../domain/model/agenda_week.dart';
import '../domain/model/professional.dart';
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
import 'widgets/week_grid.dart';

/// La agenda: el día, por profesional, o la semana de una de ellas. Se pone al día sola
/// cuando otra tablet cambia algo.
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

  /// Abre el cobro de una cita; `null` si quien mira no puede cobrar.
  final ValueChanged<AgendaAppointment>? onCharge;

  /// Una cita con el adelanto pagado se ha cancelado, o su clienta no se ha presentado:
  /// hay que ver qué pasa con él. `null` si quien mira no lleva la caja.
  final ValueChanged<AgendaAppointment>? onDepositLeft;

  /// Abre, a pantalla completa, lo que se hace con la sesión de un servicio de una cita:
  /// sus fotos de antes o su cierre.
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

  /// Cómo se ve la agenda. La semana es la del día que se ve.
  _AgendaView _view = _AgendaView.day;

  /// Se ve la semana y no el día.
  bool get _week => _view == _AgendaView.week;

  /// De quién es la semana que se ve; `null` mientras no se elige: la de quien mira, si
  /// atiende, o la de la primera.
  String? _weekOf;

  /// En un rato libre se reserva o se bloquea. Bloquear es cosa de recepción y de
  /// administración: quien solo puede reservar va derecho a la cita.
  void _tapFree(String professionalId, int minute) {
    final bookAt = widget.onBookAt;
    if (!widget.viewer.frontDesk) {
      bookAt?.call(professionalId, minute);
      return;
    }
    setState(() {
      if (bookAt == null) {
        _block = (
          professionalId: professionalId,
          startMinute: minute,
          blockId: null,
        );
      } else {
        _free = (professionalId: professionalId, minute: minute);
      }
    });
  }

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
                  view: _view,
                  // Por espacio solo se ofrece si el centro tiene espacios.
                  rooms:
                      schedule?.rooms.isNotEmpty ?? _view == _AgendaView.rooms,
                  onView: (view) => setState(() => _view = view),
                  onNewAppointment: widget.onNewAppointment,
                  onAttendNow: widget.onAttendNow,
                  onWaitlist: widget.onWaitlist,
                ),
                const OfflineBanner(),
                // A recepción, hoy: quién espera y a quién le falta pagar.
                if (!_week &&
                    schedule != null &&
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
                Expanded(
                  // Sin día todavía, o si no se pudo arrancar, lo dice el cuerpo del día.
                  child: _week && day != null
                      ? _weekBody(context, state, day)
                      : _body(context, state),
                ),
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

  /// La semana del día que se ve, de una profesional: se elige cuál si hay varias.
  Widget _weekBody(BuildContext context, AgendaState state, DateTime day) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final controller = ref.read(agendaControllerProvider.notifier);
    final monday = AgendaWeek.mondayOf(day);
    final loaded = ref.watch(agendaWeekProvider(monday));
    // Mientras se vuelve a pedir se sigue viendo la que había.
    final week = loaded.value;
    if (week == null) {
      final error = loaded.error;
      return Center(
        child: loaded.hasError
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    error is AgendaFailure &&
                            error.reason == AgendaFailureReason.unreachable
                        ? l10n.errorUnreachable
                        : l10n.agendaLoadError,
                    style: text.bodyLarge,
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: () => ref.invalidate(agendaWeekProvider(monday)),
                    child: Text(l10n.retry),
                  ),
                ],
              )
            : const CircularProgressIndicator(),
      );
    }
    final people = week.professionals;
    if (people.isEmpty) {
      return Center(child: Text(l10n.agendaWeekEmpty, style: text.bodyLarge));
    }
    bool among(String? id) => people.any((person) => person.id == id);
    final chosen = among(_weekOf)
        ? _weekOf!
        : among(widget.viewer.employeeId)
        ? widget.viewer.employeeId
        : people.first.id;
    final canTapFree = widget.onBookAt != null || widget.viewer.frontDesk;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Con una sola persona no hay nada que elegir.
        if (people.length > 1)
          _WeekPeople(
            people: people,
            selected: chosen,
            onSelected: (id) => setState(() => _weekOf = id),
          ),
        Expanded(
          child: WeekGrid(
            week: week,
            professionalId: chosen,
            today: state.today,
            nowMinute: state.nowMinute,
            // La cita se abre sobre la semana: su día pasa a ser el que se ve.
            onOpen: (date, appointmentId) {
              setState(() => _openId = appointmentId);
              if (date != state.day) {
                unawaited(controller.showDay(date));
              }
            },
            onOpenDay: (date) {
              setState(() => _view = _AgendaView.day);
              unawaited(controller.showDay(date));
            },
            onTapFree: canTapFree
                ? (date, minute) async {
                    // Reservar y bloquear son del día que se ve: primero se va a él.
                    if (date != state.day || state.schedule == null) {
                      await controller.showDay(date);
                    }
                    if (mounted) {
                      _tapFree(chosen, minute);
                    }
                  }
                : null,
          ),
        ),
      ],
    );
  }

  Widget _grid(AgendaState state, AgendaDay schedule) {
    return DayGrid(
      schedule: schedule,
      byRoom: _view == _AgendaView.rooms && schedule.rooms.isNotEmpty,
      nowMinute: state.showingToday ? state.nowMinute : null,
      onOpen: (appointmentId) => setState(() => _openId = appointmentId),
      onTapFree: widget.onBookAt == null && !widget.viewer.frontDesk
          ? null
          : (column, minute) => _tapFree(column.professional.id, minute),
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

/// Cómo se ve la agenda: el día por profesional, el día por espacio o la semana de una
/// profesional.
enum _AgendaView { day, rooms, week }

/// Barra superior: el día o la semana que se ve, cómo moverse a otro y la acción
/// principal.
class _DayBar extends ConsumerWidget {
  const _DayBar({
    required this.state,
    required this.view,
    required this.rooms,
    required this.onView,
    required this.onNewAppointment,
    required this.onAttendNow,
    required this.onWaitlist,
  });

  final AgendaState state;

  final _AgendaView view;

  /// El centro tiene espacios: el día se puede ver también por espacio.
  final bool rooms;
  final ValueChanged<_AgendaView> onView;
  final VoidCallback? onNewAppointment;
  final VoidCallback? onAttendNow;
  final VoidCallback? onWaitlist;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(agendaControllerProvider.notifier);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final day = state.day;
    final today = state.today;
    final week = view == _AgendaView.week;
    // «Hoy» sobra si ya se está en hoy; en la semana, si es la de hoy.
    final onToday = week
        ? day != null &&
              today != null &&
              AgendaWeek.mondayOf(day) == AgendaWeek.mondayOf(today)
        : state.showingToday;
    final String title;
    if (day == null) {
      title = '';
    } else if (week) {
      final monday = AgendaWeek.mondayOf(day);
      final dates = DateFormat.MMMd(locale);
      title =
          '${dates.format(monday)} – '
          '${dates.format(monday.add(const Duration(days: AgendaWeek.length - 1)))}';
    } else {
      title = DateFormat.MMMMEEEEd(locale).format(day);
    }
    return Container(
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.mist)),
      ),
      child: Row(
        children: [
          IconButton.outlined(
            onPressed: day == null
                ? null
                : week
                ? controller.showPreviousWeek
                : controller.showPreviousDay,
            tooltip: week ? l10n.agendaPreviousWeek : l10n.agendaPreviousDay,
            icon: const Icon(Icons.chevron_left),
          ),
          const SizedBox(width: 8),
          IconButton.outlined(
            onPressed: day == null
                ? null
                : week
                ? controller.showNextWeek
                : controller.showNextDay,
            tooltip: week ? l10n.agendaNextWeek : l10n.agendaNextDay,
            icon: const Icon(Icons.chevron_right),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.headlineMedium
                  ?.copyWith(fontSize: 22),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (day != null && !onToday) ...[
            OutlinedButton(
              onPressed: controller.showToday,
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
              child: Text(l10n.agendaToday),
            ),
            const SizedBox(width: 12),
          ],
          Segments<_AgendaView>(
            selected: view,
            labels: {
              _AgendaView.day: l10n.agendaViewDay,
              if (rooms) _AgendaView.rooms: l10n.agendaViewRooms,
              _AgendaView.week: l10n.agendaViewWeek,
            },
            onSelected: onView,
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

/// De quién es la semana que se ve: una persona de las que tienen algo en ella.
class _WeekPeople extends StatelessWidget {
  const _WeekPeople({
    required this.people,
    required this.selected,
    required this.onSelected,
  });

  final List<Professional> people;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(22));
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.mist)),
      ),
      // Si son muchas, la fila se desliza: no crece ni le quita sitio a la semana.
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        child: Row(
          children: [
            for (final person in people)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Semantics(
                  button: true,
                  inMutuallyExclusiveGroup: true,
                  checked: person.id == selected,
                  child: Material(
                    color: person.id == selected
                        ? AppColors.accentSoft
                        : AppColors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: radius,
                      side: BorderSide(
                        color: person.id == selected
                            ? AppColors.accent
                            : AppColors.line,
                        width: person.id == selected ? 1.5 : 1,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => onSelected(person.id),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(6, 6, 16, 6),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            InitialsAvatar(
                              name: person.fullName,
                              size: 32,
                              color: switch (person.color) {
                                null => null,
                                final color => Color(color),
                              },
                            ),
                            const SizedBox(width: 10),
                            Text(
                              person.fullName,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: person.id == selected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: AppColors.ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
