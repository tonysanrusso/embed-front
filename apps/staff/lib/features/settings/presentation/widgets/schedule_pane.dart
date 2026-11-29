import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/schedule_editor.dart';
import '../../application/settings_ports.dart';
import '../../domain/model/settings_failure.dart';
import '../../domain/model/week_hours.dart';
import 'distinct_days_card.dart';
import 'holidays_card.dart';
import 'save_row.dart';
import 'schedule_text.dart';
import 'settings_card.dart';
import 'settings_failure_text.dart';
import 'slots_editor.dart';

/// El apartado «Horario», de lo general a lo concreto: la semana, los días que no la
/// siguen y los feriados.
class SchedulePane extends ConsumerWidget {
  const SchedulePane({required this.onChanged, super.key});

  /// Ha cambiado cuándo abre el centro: la agenda, que lo tenía leído, ya no está al día.
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final distinctDays = ref.watch(distinctDaysProvider);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(40, 32, 40, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.settingsSchedule,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 18),
          SettingsCard(
            title: l10n.scheduleWeek,
            value: ref.watch(weekHoursProvider),
            onRetry: () => ref.invalidate(weekHoursProvider),
            builder: (week) => _WeekForm(week: week, onSaved: onChanged),
          ),
          const SizedBox(height: 14),
          SettingsCard(
            title: l10n.scheduleDistinct,
            value: distinctDays,
            onRetry: () => ref.invalidate(distinctDaysProvider),
            builder: (days) =>
                DistinctDaysCard(days: days, onChanged: onChanged),
          ),
          const SizedBox(height: 14),
          SettingsCard(
            title: l10n.scheduleHolidays,
            value: distinctDays,
            onRetry: () => ref.invalidate(distinctDaysProvider),
            builder: (days) => HolidaysCard(days: days, onChanged: onChanged),
          ),
        ],
      ),
    );
  }
}

/// La semana: cada día abre o no y, si abre, en uno o más tramos.
class _WeekForm extends ConsumerStatefulWidget {
  const _WeekForm({required this.week, required this.onSaved});

  final WeekHours week;
  final VoidCallback onSaved;

  @override
  ConsumerState<_WeekForm> createState() => _WeekFormState();
}

class _WeekFormState extends ConsumerState<_WeekForm> {
  /// Lo que hay guardado: con ello se sabe si algo ha cambiado.
  late WeekHours _saved = widget.week;
  late WeekHours _week = widget.week;
  bool _busy = false;
  bool _justSaved = false;
  SettingsFailure? _failure;

  /// Citas ya reservadas que el horario recién guardado deja fuera.
  int _affected = 0;

  void _change(WeekHours week) => setState(() {
    _week = week;
    _failure = null;
    _justSaved = false;
    _affected = 0;
  });

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      final change = await ref.read(scheduleEditorProvider).saveWeek(_week);
      _saved = change.week;
      _week = change.week;
      _affected = change.affectedAppointments;
      _justSaved = true;
      widget.onSaved();
    } on SettingsFailure catch (failure) {
      _failure = failure;
    }
    if (mounted) {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    String dayName(int day) => weekdayName(locale, day);
    final failure = _failure;
    final model = _week.firstOpenDay;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final day in WeekHours.weekdays) ...[
          if (day != WeekHours.weekdays.first)
            const Divider(height: 1, color: AppColors.line),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                SizedBox(
                  width: 120,
                  child: Text(
                    dayName(day),
                    style: text.titleMedium?.copyWith(
                      color: _week.opensOn(day) ? null : AppColors.inkMuted,
                    ),
                  ),
                ),
                Switch(
                  value: _week.opensOn(day),
                  onChanged: _busy
                      ? null
                      : (opens) => _change(
                          opens ? _week.opening(day) : _week.closing(day),
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _week.opensOn(day)
                      ? SlotsEditor(
                          slots: _week.slotsOf(day),
                          enabled: !_busy,
                          onChanged: (slots) =>
                              _change(_week.withDay(day, slots)),
                        )
                      : Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: StatusTag(
                            l10n.scheduleClosed,
                            tone: StatusTone.inactive,
                          ),
                        ),
                ),
              ],
            ),
          ),
          if (!_week.dayValid(day))
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                l10n.scheduleSlotInvalid,
                style: text.bodyMedium?.copyWith(color: AppColors.danger),
              ),
            ),
        ],
        const SizedBox(height: 8),
        // Lo normal es que casi todos los días abran igual: se pone uno y se copia.
        if (model != null && WeekHours.weekdays.where(_week.opensOn).length > 1)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: _busy ? null : () => _change(_week.copying(model)),
              child: Text(l10n.scheduleCopy(dayName(model).toLowerCase())),
            ),
          ),
        if (failure != null) ...[
          const SizedBox(height: 12),
          NoticeBanner(text: settingsFailureText(l10n, failure)),
        ],
        const SizedBox(height: 12),
        SaveRow(
          saved: _justSaved,
          changed: _week != _saved,
          onSave: _busy || !_week.valid || _week == _saved ? null : _save,
        ),
        if (_affected > 0) ...[
          const SizedBox(height: 12),
          NoticeBanner(text: l10n.scheduleAffected(_affected), blocking: false),
        ],
      ],
    );
  }
}
