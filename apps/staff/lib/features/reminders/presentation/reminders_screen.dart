import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../core/ui/clock_text.dart';

import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';

import '../../../l10n/app_localizations.dart';
import '../application/reminders_desk.dart';
import '../application/reminders_ports.dart';
import '../domain/model/reminder.dart';
import '../domain/model/reminders_failure.dart';

/// «Preparar el día»: las citas de un día que están por llegar, para que recepción avise a
/// cada clienta por WhatsApp con un toque, apunte quién confirma y deje listo lo que falte
/// antes de que lleguen: los datos de su ficha o el adelanto. Empieza en mañana, que es a
/// quien se avisa; «Hoy» está a un toque, y con las flechas se va a otro día, porque el
/// sábado se avisa a las del lunes.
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

  /// La cita con la que se está haciendo algo.
  String? _busyId;
  RemindersFailure? _failure;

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

  void _show(int ahead) => setState(() {
    _ahead = ahead;
    _failure = null;
  });

  Future<void> _run(
    Reminder reminder,
    DateTime day,
    Future<void> Function(RemindersDesk desk) action,
  ) async {
    setState(() {
      _busyId = reminder.appointmentId;
      _failure = null;
    });
    try {
      await action(ref.read(remindersDeskProvider));
      // Hasta que no se ve cómo ha quedado no se deja seguir.
      await ref.read(dayRemindersProvider(day).future);
    } on RemindersFailure catch (failure) {
      _failure = failure;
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
    final day = switch (today.value) {
      final today? => DateTime(today.year, today.month, today.day + _ahead),
      null => null,
    };
    final reminders = day == null ? null : ref.watch(dayRemindersProvider(day));
    final failure = _failure;

    String failureText(RemindersFailure failure) => switch (failure.reason) {
      RemindersFailureReason.unreachable => l10n.errorUnreachable,
      RemindersFailureReason.centerSuspended => l10n.errorCenterSuspended,
      RemindersFailureReason.appointmentGone => l10n.remindersGone,
      RemindersFailureReason.cannotOpen => l10n.remindersCannotOpen,
      RemindersFailureReason.unexpected => l10n.remindersError,
    };

    /// Algo que resolver antes de que llegue: qué es, y el botón que lo resuelve.
    Widget toSettle(String what, String action, VoidCallback onPressed) =>
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.warningSoft,
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      what,
                      style: text.bodyMedium?.copyWith(
                        color: AppColors.warning,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton(
                    onPressed: _busyId == null ? onPressed : null,
                    child: Text(action),
                  ),
                ],
              ),
            ),
          ),
        );

    Widget row(Reminder reminder, DateTime day) {
      final busy = _busyId != null;
      final sentAt = reminder.sentAt;
      void send() => _run(reminder, day, (desk) => desk.send(reminder, day));
      void confirm() =>
          _run(reminder, day, (desk) => desk.confirm(reminder, day));
      void unconfirm() =>
          _run(reminder, day, (desk) => desk.unconfirm(reminder, day));
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Material(
          color: AppColors.white,
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    SizedBox(
                      width: 74,
                      child: Text(
                        clockText(
                          reminder.startsAt.hour * 60 +
                              reminder.startsAt.minute,
                        ),
                        style: text.headlineSmall,
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(reminder.clientName, style: text.titleMedium),
                          const SizedBox(height: 2),
                          Text(reminder.services.join(', '), style: muted),
                          Text(
                            reminder.message,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: text.bodySmall?.copyWith(
                              color: AppColors.inkMuted,
                            ),
                          ),
                          const SizedBox(height: 8),
                          // En qué está: si se le ha avisado, si ha dicho que viene y
                          // si es la primera vez que viene.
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
                              if (reminder.pending.contains(
                                ReminderPending.firstVisit,
                              ))
                                StatusTag(
                                  l10n.remindersFirstVisit,
                                  tone: StatusTone.highlight,
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Confirmada por error: se quita, discreto, al lado de lo demás.
                    if (reminder.confirmed) ...[
                      TextButton(
                        onPressed: busy ? null : unconfirm,
                        child: Text(l10n.unconfirmAction),
                      ),
                      const SizedBox(width: 8),
                    ],
                    // Lo que toca hacer va relleno: primero avisar; avisada, apuntar
                    // que confirma. Lo otro queda al lado, más discreto.
                    if (!reminder.sent) ...[
                      if (!reminder.confirmed) ...[
                        OutlinedButton(
                          onPressed: busy ? null : confirm,
                          child: Text(l10n.remindersConfirm),
                        ),
                        const SizedBox(width: 8),
                      ],
                      FilledButton(
                        onPressed: busy ? null : send,
                        child: Text(l10n.remindersWhatsapp),
                      ),
                    ] else ...[
                      // Avisada, se puede volver a abrir: a veces hay que insistir.
                      TextButton(
                        onPressed: busy ? null : send,
                        child: Text(l10n.remindersOpenAgain),
                      ),
                      if (!reminder.confirmed) ...[
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: busy ? null : confirm,
                          child: Text(l10n.remindersConfirm),
                        ),
                      ],
                    ],
                  ],
                ),
                if (reminder.pending.contains(ReminderPending.incompleteRecord))
                  toSettle(
                    l10n.remindersIncompleteRecord,
                    l10n.remindersCompleteData,
                    () => widget.onCompleteData(
                      reminder.appointmentId,
                      reminder.clientId,
                    ),
                  ),
                if (reminder.pending.contains(ReminderPending.unpaidDeposit))
                  toSettle(
                    l10n.remindersUnpaidDeposit,
                    l10n.remindersChargeDeposit,
                    () => widget.onChargeDeposit(
                      reminder.appointmentId,
                      reminder.clientName,
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    return ColoredBox(
      color: AppColors.stone,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(40, 28, 40, 28),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(l10n.remindersTitle, style: text.headlineLarge),
              ),
              // Los dos días de siempre, a un toque.
              OptionButton(
                label: l10n.remindersToday,
                selected: _ahead == 0,
                pill: true,
                onTap: () => _show(0),
              ),
              const SizedBox(width: 8),
              OptionButton(
                label: l10n.remindersTomorrow,
                selected: _ahead == 1,
                pill: true,
                onTap: () => _show(1),
              ),
              const SizedBox(width: 12),
              IconButton(
                tooltip: l10n.remindersPreviousDay,
                onPressed: _ahead > 0 ? () => _show(_ahead - 1) : null,
                icon: const Icon(Icons.chevron_left),
              ),
              SizedBox(
                // Cabe el día más largo en una línea: «miércoles, 30 de septiembre».
                width: 280,
                child: Text(
                  day == null ? '' : DateFormat.MMMMEEEEd(locale).format(day),
                  textAlign: TextAlign.center,
                  style: text.titleMedium,
                ),
              ),
              IconButton(
                tooltip: l10n.remindersNextDay,
                onPressed: _ahead < RemindersScreen.horizonDays
                    ? () => _show(_ahead + 1)
                    : null,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(l10n.remindersHint, style: muted),
          const SizedBox(height: 10),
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
          else if (day == null || !(reminders?.hasValue ?? false))
            const Align(
              alignment: AlignmentDirectional.centerStart,
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            )
          else ...[
            Text(
              reminders!.requireValue.all.isEmpty
                  ? l10n.remindersNone
                  : l10n.remindersSummary(
                      reminders.requireValue.all.length,
                      reminders.requireValue.unsent,
                      reminders.requireValue.toSettle,
                    ),
              style: text.titleMedium,
            ),
            if (failure != null) ...[
              const SizedBox(height: 12),
              NoticeBanner(text: failureText(failure)),
            ],
            const SizedBox(height: 14),
            for (final reminder in reminders.requireValue.all)
              row(reminder, day),
          ],
        ],
      ),
    );
  }
}
