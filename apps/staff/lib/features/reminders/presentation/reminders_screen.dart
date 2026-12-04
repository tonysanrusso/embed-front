import 'dart:math' as math;

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/clock_text.dart';
import '../../../l10n/app_localizations.dart';
import '../application/reminders_desk.dart';
import '../application/reminders_ports.dart';
import '../domain/model/reminder.dart';
import '../domain/model/reminders_failure.dart';

/// «Preparar el día»: las citas de un día que están por llegar, para que recepción avise a
/// cada clienta por WhatsApp con un toque, apunte quién confirma y deje listo lo que falte
/// antes de que lleguen: los datos de su ficha o el adelanto. Empieza en mañana, que es a
/// quien se avisa; los demás días están a un toque en la tira de arriba, porque el sábado
/// se avisa a las del lunes.
class RemindersScreen extends ConsumerStatefulWidget {
  const RemindersScreen({
    required this.active,
    required this.onCompleteData,
    required this.onChargeDeposit,
    super.key,
  });

  /// La sección está a la vista: al volver a ella se vuelve a leer, porque las citas
  /// cambian a lo largo del día.
  final bool active;

  /// Abre los datos de la clienta de esa cita para completarlos.
  final void Function(String appointmentId, String clientId) onCompleteData;

  /// Abre el cobro del adelanto de esa cita, de esa clienta.
  final void Function(String appointmentId, String clientName) onChargeDeposit;

  /// Hasta cuántos días por delante se puede mirar.
  static const horizonDays = 14;

  @override
  ConsumerState<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends ConsumerState<RemindersScreen> {
  /// Cuántos días después de hoy se está mirando. Por defecto, mañana.
  int _ahead = 1;

  /// Qué citas del día se miran: todas, o solo las que piden algo.
  ReminderFilter _filter = ReminderFilter.all;

  /// La cita con la que se está haciendo algo.
  String? _busyId;

  /// Lo que ha fallado, y con qué cita: se dice en la suya, que es donde se está mirando.
  ({String appointmentId, RemindersFailure failure})? _failed;

  @override
  void didUpdateWidget(RemindersScreen old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active) {
      // Después de pintar: mientras se pinta no se puede pedir que algo se vuelva a leer.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ref
            ..invalidate(remindersTodayProvider)
            ..invalidate(dayRemindersProvider);
        }
      });
    }
  }

  /// Otro día se empieza a mirar entero.
  void _show(int ahead) => setState(() {
    _ahead = ahead;
    _filter = ReminderFilter.all;
    _failed = null;
  });

  Future<void> _run(
    Reminder reminder,
    DateTime day,
    Future<void> Function(RemindersDesk desk) action,
  ) async {
    setState(() {
      _busyId = reminder.appointmentId;
      _failed = null;
    });
    try {
      await action(ref.read(remindersDeskProvider));
      // Hasta que no se ve cómo ha quedado no se deja seguir.
      await ref.read(dayRemindersProvider(day).future);
    } on RemindersFailure catch (failure) {
      _failed = (appointmentId: reminder.appointmentId, failure: failure);
    }
    if (mounted) {
      setState(() => _busyId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final today = ref.watch(remindersTodayProvider);
    final first = today.value;
    final day = first == null
        ? null
        : DateTime(first.year, first.month, first.day + _ahead);
    final reminders = day == null ? null : ref.watch(dayRemindersProvider(day));
    final loaded = (reminders?.hasValue ?? false)
        ? reminders!.requireValue
        : null;
    final failed = _failed;
    final busy = _busyId != null;

    String failureText(RemindersFailure failure) => switch (failure.reason) {
      RemindersFailureReason.unreachable => l10n.errorUnreachable,
      RemindersFailureReason.centerSuspended => l10n.errorCenterSuspended,
      RemindersFailureReason.appointmentGone => l10n.remindersGone,
      RemindersFailureReason.cannotOpen => l10n.remindersCannotOpen,
      RemindersFailureReason.unexpected => l10n.remindersError,
    };

    // Qué día es, dicho como se piensa: «Mañana · sábado, 21 de noviembre».
    final dayText = day == null
        ? ''
        : [
            if (_ahead == 0) l10n.remindersToday,
            if (_ahead == 1) l10n.remindersTomorrow,
            DateFormat.MMMMEEEEd(locale).format(day),
          ].join(' · ');

    return ColoredBox(
      color: AppColors.stone,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(40, 28, 40, 28),
        children: [
          Text(l10n.remindersTitle, style: text.headlineLarge),
          const SizedBox(height: 4),
          Text(
            dayText,
            style: text.bodyLarge?.copyWith(color: AppColors.inkSoft),
          ),
          const SizedBox(height: 18),
          if (first != null) ...[
            _DayStrip(
              today: first,
              selected: _ahead,
              days: RemindersScreen.horizonDays + 1,
              onSelected: _show,
            ),
            const SizedBox(height: 18),
          ],
          if (today.hasError || (reminders?.hasError ?? false))
            Row(
              children: [
                Expanded(child: Text(l10n.remindersLoadError, style: muted)),
                TextButton(
                  onPressed: () => ref
                    ..invalidate(remindersTodayProvider)
                    ..invalidate(dayRemindersProvider),
                  child: Text(l10n.retry),
                ),
              ],
            )
          else if (day == null || loaded == null)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (loaded.all.isEmpty)
            _Nothing(title: l10n.remindersNone, hint: l10n.remindersNoneHint)
          else ...[
            // Cómo va el día, y a la vez qué se mira: cada cifra deja solo las suyas.
            Row(
              children: [
                for (final (index, filter)
                    in ReminderFilter.values.indexed) ...[
                  if (index > 0) const SizedBox(width: 12),
                  Expanded(
                    child: _StatTile(
                      count: loaded.count(filter),
                      label: switch (filter) {
                        ReminderFilter.all => l10n.remindersStatAll,
                        ReminderFilter.unsent => l10n.remindersNotSent,
                        ReminderFilter.unconfirmed =>
                          l10n.remindersNotConfirmed,
                        ReminderFilter.toSettle => l10n.remindersStatSettle,
                      },
                      selected: _filter == filter,
                      // Lo que queda por hacer pesa; lo que ya está, no.
                      quiet:
                          filter != ReminderFilter.all &&
                          loaded.count(filter) == 0,
                      onTap: () => setState(() => _filter = filter),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 10),
            Text(l10n.remindersHint, style: muted),
            const SizedBox(height: 14),
            if (loaded.only(_filter).isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(l10n.remindersFilterNone, style: text.bodyLarge),
              ),
            for (final reminder in loaded.only(_filter))
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _ReminderCard(
                  reminder: reminder,
                  busy: busy,
                  failure: failed?.appointmentId == reminder.appointmentId
                      ? failureText(failed!.failure)
                      : null,
                  onSend: () =>
                      _run(reminder, day, (desk) => desk.send(reminder, day)),
                  onConfirm: () => _run(
                    reminder,
                    day,
                    (desk) => desk.confirm(reminder, day),
                  ),
                  onUnconfirm: () => _run(
                    reminder,
                    day,
                    (desk) => desk.unconfirm(reminder, day),
                  ),
                  onCompleteData: () => widget.onCompleteData(
                    reminder.appointmentId,
                    reminder.clientId,
                  ),
                  onChargeDeposit: () => widget.onChargeDeposit(
                    reminder.appointmentId,
                    reminder.clientName,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// Los días que se pueden preparar, de hoy en adelante, a un toque cada uno.
class _DayStrip extends StatelessWidget {
  const _DayStrip({
    required this.today,
    required this.selected,
    required this.days,
    required this.onSelected,
  });

  static const _gap = 6.0;

  /// Por debajo de esto el número no respira: la tira se desliza.
  static const _minWidth = 58.0;

  final DateTime today;

  /// Cuántos días después de hoy es el que se mira.
  final int selected;
  final int days;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    return LayoutBuilder(
      builder: (context, box) {
        final width = math.max(
          _minWidth,
          (box.maxWidth - _gap * (days - 1)) / days,
        );
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var ahead = 0; ahead < days; ahead++) ...[
                if (ahead > 0) const SizedBox(width: _gap),
                _DayChip(
                  width: width,
                  date: DateTime(today.year, today.month, today.day + ahead),
                  // Hoy se llama hoy; los demás, por su día de la semana.
                  label: ahead == 0
                      ? l10n.remindersToday.toUpperCase()
                      : DateFormat.E(locale)
                            .format(
                              DateTime(
                                today.year,
                                today.month,
                                today.day + ahead,
                              ),
                            )
                            .toUpperCase(),
                  selected: ahead == selected,
                  onTap: () => onSelected(ahead),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// Un día de la tira.
class _DayChip extends StatelessWidget {
  const _DayChip({
    required this.width,
    required this.date,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final double width;
  final DateTime date;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    const radius = BorderRadius.all(Radius.circular(14));
    return Semantics(
      button: true,
      inMutuallyExclusiveGroup: true,
      checked: selected,
      label: DateFormat.MMMMEEEEd(locale).format(date),
      excludeSemantics: true,
      child: Material(
        color: selected ? AppColors.accent : AppColors.white,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: SizedBox(
            width: width,
            height: 64,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: text.labelSmall?.copyWith(
                    fontSize: 11,
                    letterSpacing: 1.2,
                    color: selected
                        ? AppColors.onGraphiteMuted
                        : AppColors.inkMuted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${date.day}',
                  style: text.headlineMedium?.copyWith(
                    fontSize: 22,
                    color: selected ? AppColors.white : AppColors.ink,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Una cifra del día que, al tocarla, deja a la vista solo sus citas.
class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.count,
    required this.label,
    required this.selected,
    required this.quiet,
    required this.onTap,
  });

  final int count;
  final String label;
  final bool selected;

  /// No queda ninguna así: se lee apagada.
  final bool quiet;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    const radius = BorderRadius.all(Radius.circular(16));
    return Semantics(
      button: true,
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: Material(
        color: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: selected ? AppColors.accent : AppColors.white,
            width: 1.5,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
            child: Row(
              children: [
                Text(
                  '$count',
                  style: text.headlineMedium?.copyWith(
                    fontSize: 30,
                    color: quiet ? AppColors.line : AppColors.ink,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: text.bodyMedium?.copyWith(
                      color: quiet ? AppColors.inkMuted : AppColors.inkSoft,
                      fontWeight: selected ? FontWeight.w600 : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Un día sin citas por llegar: se dice con calma, no con una pantalla en blanco.
class _Nothing extends StatelessWidget {
  const _Nothing({required this.title, required this.hint});

  final String title;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Material(
      color: AppColors.white,
      borderRadius: const BorderRadius.all(Radius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 44, 32, 44),
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: AppColors.accentSoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.event_available_outlined,
                size: 30,
                color: AppColors.accent,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: text.headlineMedium?.copyWith(fontSize: 24),
            ),
            const SizedBox(height: 6),
            Text(
              hint,
              textAlign: TextAlign.center,
              style: text.bodyLarge?.copyWith(color: AppColors.inkMuted),
            ),
          ],
        ),
      ),
    );
  }
}

/// Una cita por llegar: a quién y a qué hora, en qué está, lo que toca hacer con ella y
/// lo que le falta por dejar listo.
class _ReminderCard extends StatelessWidget {
  const _ReminderCard({
    required this.reminder,
    required this.busy,
    required this.failure,
    required this.onSend,
    required this.onConfirm,
    required this.onUnconfirm,
    required this.onCompleteData,
    required this.onChargeDeposit,
  });

  final Reminder reminder;

  /// Se está haciendo algo con alguna cita: mientras, no se toca ninguna.
  final bool busy;

  /// Lo último que se intentó con ella no se ha podido hacer: por qué.
  final String? failure;
  final VoidCallback onSend;
  final VoidCallback onConfirm;
  final VoidCallback onUnconfirm;
  final VoidCallback onCompleteData;
  final VoidCallback onChargeDeposit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final sentAt = reminder.sentAt;
    final failure = this.failure;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    return Material(
      color: AppColors.white,
      borderRadius: const BorderRadius.all(Radius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 18, 18, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // La hora, arriba con el nombre; lo que se hace con la cita, centrado a su
            // altura.
            Row(
              children: [
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 84,
                        child: Text(
                          clockText(
                            reminder.startsAt.hour * 60 +
                                reminder.startsAt.minute,
                          ),
                          style: text.headlineMedium?.copyWith(
                            fontSize: 26,
                            height: 1.1,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Que es su primera visita se sabe con su nombre.
                            Wrap(
                              spacing: 10,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  reminder.clientName,
                                  style: text.titleMedium?.copyWith(
                                    fontSize: 18,
                                  ),
                                ),
                                if (reminder.pending.contains(
                                  ReminderPending.firstVisit,
                                ))
                                  StatusTag(
                                    l10n.remindersFirstVisit,
                                    tone: StatusTone.highlight,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(reminder.services.join(', '), style: muted),
                            const SizedBox(height: 8),
                            // El mensaje que se le envía, o el que ya salió.
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.only(top: 3),
                                  child: Icon(
                                    Icons.chat_bubble_outline,
                                    size: 14,
                                    color: AppColors.inkMuted,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    reminder.message,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: text.bodySmall,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            // En qué está: si se le ha avisado y si ha dicho que viene.
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              children: [
                                StatusTag(
                                  sentAt == null
                                      ? l10n.remindersNotSent
                                      : l10n.remindersSentAt(
                                          clockText(
                                            sentAt.hour * 60 + sentAt.minute,
                                          ),
                                        ),
                                  tone: sentAt == null
                                      ? StatusTone.neutral
                                      : StatusTone.info,
                                ),
                                StatusTag(
                                  reminder.confirmed
                                      ? l10n.remindersConfirmed
                                      : l10n.remindersNotConfirmed,
                                  tone: reminder.confirmed
                                      ? StatusTone.info
                                      : StatusTone.neutral,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                // Confirmada por error: se quita, discreto, al lado de lo demás.
                if (reminder.confirmed) ...[
                  TextButton(
                    onPressed: busy ? null : onUnconfirm,
                    child: Text(l10n.unconfirmAction),
                  ),
                  const SizedBox(width: 8),
                ],
                // Lo que toca hacer va relleno: primero avisar; avisada, apuntar que
                // confirma. Lo otro queda al lado, más discreto.
                if (!reminder.sent) ...[
                  if (!reminder.confirmed) ...[
                    OutlinedButton(
                      onPressed: busy ? null : onConfirm,
                      child: Text(l10n.remindersConfirm),
                    ),
                    const SizedBox(width: 8),
                  ],
                  FilledButton(
                    onPressed: busy ? null : onSend,
                    child: Text(l10n.remindersWhatsapp),
                  ),
                ] else ...[
                  // Avisada, se puede volver a abrir: a veces hay que insistir.
                  TextButton(
                    onPressed: busy ? null : onSend,
                    child: Text(l10n.remindersOpenAgain),
                  ),
                  if (!reminder.confirmed) ...[
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: busy ? null : onConfirm,
                      child: Text(l10n.remindersConfirm),
                    ),
                  ],
                ],
              ],
            ),
            if (failure != null) ...[
              const SizedBox(height: 10),
              NoticeBanner(text: failure),
            ],
            if (reminder.pending.contains(ReminderPending.incompleteRecord))
              _ToSettle(
                what: l10n.remindersIncompleteRecord,
                action: l10n.remindersCompleteData,
                onPressed: busy ? null : onCompleteData,
              ),
            if (reminder.pending.contains(ReminderPending.unpaidDeposit))
              _ToSettle(
                what: l10n.remindersUnpaidDeposit,
                action: l10n.remindersChargeDeposit,
                onPressed: busy ? null : onChargeDeposit,
              ),
          ],
        ),
      ),
    );
  }
}

/// Algo que resolver antes de que llegue: qué es, y el botón que lo resuelve.
class _ToSettle extends StatelessWidget {
  const _ToSettle({
    required this.what,
    required this.action,
    required this.onPressed,
  });

  final String what;
  final String action;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.warningSoft,
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
          child: Row(
            children: [
              const Icon(
                Icons.error_outline,
                size: 18,
                color: AppColors.warning,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  what,
                  style: text.bodyMedium?.copyWith(color: AppColors.warning),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton(
                onPressed: onPressed,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  backgroundColor: AppColors.white,
                ),
                child: Text(action),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
