import 'package:embed_shared/ui/widgets/inline_error.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import 'package:embed_shared/ui/pickers/date_picker.dart';

import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/staff_schedule_editor.dart';
import '../../domain/model/settings_failure.dart';
import '../../domain/model/staff_schedule.dart';
import 'save_row.dart';
import 'schedule_text.dart';
import 'settings_failure_text.dart';

/// El horario de una profesional: o el del centro, o uno propio hecho de turnos, que
/// puede rotar. Rige desde el día que se elige; el anterior se conserva hasta la víspera.
class TeamScheduleForm extends ConsumerStatefulWidget {
  const TeamScheduleForm({
    required this.employeeId,
    required this.schedule,
    required this.onChanged,
    super.key,
  });

  final String employeeId;
  final StaffSchedule schedule;

  /// Ha cambiado cuándo trabaja: la agenda lo pinta.
  final VoidCallback onChanged;

  @override
  ConsumerState<TeamScheduleForm> createState() => _TeamScheduleFormState();
}

class _TeamScheduleFormState extends ConsumerState<TeamScheduleForm> {
  /// El último horario guardado: de él se parte, y con él se sabe si algo ha cambiado.
  late StaffPattern? _saved = widget.schedule.latest;
  late bool _own = !(_saved?.followsCenter ?? true);
  late int _cycle = _saved?.cycleWeeks ?? 1;
  late final _days = {...?_saved?.days};

  // Si ya tiene uno para más adelante, se parte de su fecha: guardarlo lo sustituye.
  late DateTime _from = widget.schedule.upcoming?.from ?? widget.schedule.today;
  bool _busy = false;
  bool _justSaved = false;
  int _affected = 0;
  SettingsFailure? _failure;

  /// Lo elegido, tal como se guardaría.
  StaffPattern get _typed => _own
      ? StaffPattern(
          from: _from,
          cycleWeeks: _cycle,
          days: {
            for (final entry in _days.entries)
              if (entry.key.$1 <= _cycle) entry.key: entry.value,
          },
        )
      : StaffPattern.center(from: _from);

  void _touch(VoidCallback change) => setState(() {
    change();
    _failure = null;
    _justSaved = false;
    _affected = 0;
  });

  Future<void> _pickFrom(String title) async {
    final picked = await ref.read(datePickerProvider)(
      context,
      title: title,
      initial: _from,
      first: widget.schedule.today,
    );
    if (picked != null && mounted) {
      _touch(() => _from = picked);
    }
  }

  Future<void> _save(StaffPattern pattern) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      _affected = await ref
          .read(staffScheduleEditorProvider)
          .assign(widget.employeeId, pattern);
      _saved = pattern;
      _justSaved = true;
      widget.onChanged();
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
    final schedule = widget.schedule;
    final current = schedule.current;
    final upcoming = schedule.upcoming;
    final typed = _typed;
    final failure = _failure;
    final hint = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          current == null
              ? l10n.teamScheduleNowNone
              : current.followsCenter
              ? l10n.teamScheduleNowCenter
              : l10n.teamScheduleNowOwn,
          style: text.bodyLarge,
        ),
        if (upcoming != null)
          Text(
            upcoming.followsCenter
                ? l10n.teamScheduleNextCenter(dayLabel(locale, upcoming.from))
                : l10n.teamScheduleNextOwn(dayLabel(locale, upcoming.from)),
            style: hint,
          ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OptionButton(
              label: l10n.teamScheduleCenter,
              selected: !_own,
              pill: true,
              onTap: () => _touch(() => _own = false),
            ),
            OptionButton(
              label: l10n.teamScheduleOwn,
              selected: _own,
              pill: true,
              onTap: () => _touch(() => _own = true),
            ),
          ],
        ),
        if (_own && schedule.shifts.isEmpty) ...[
          const SizedBox(height: 12),
          NoticeBanner(text: l10n.teamScheduleNoShifts, blocking: false),
        ] else if (_own) ...[
          const Divider(height: 28, color: AppColors.line),
          Row(
            children: [
              SizedBox(
                width: 150,
                child: Text(l10n.teamScheduleRepeats, style: hint),
              ),
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (
                      var weeks = 1;
                      weeks <= StaffPattern.maxCycleWeeks;
                      weeks++
                    )
                      OptionButton(
                        label: l10n.teamScheduleWeeks(weeks),
                        selected: _cycle == weeks,
                        pill: true,
                        onTap: () => _touch(() => _cycle = weeks),
                      ),
                  ],
                ),
              ),
            ],
          ),
          for (var week = 1; week <= _cycle; week++) ...[
            if (_cycle > 1)
              Padding(
                padding: const EdgeInsets.only(top: 16, bottom: 4),
                child: Text(
                  week == 1
                      ? l10n.teamScheduleFirstWeek
                      : l10n.teamScheduleWeek(week),
                  style: text.titleMedium,
                ),
              )
            else
              const SizedBox(height: 10),
            for (var day = 1; day <= 7; day++) ...[
              const Divider(height: 1, color: AppColors.line),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 130,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(
                          weekdayName(locale, day),
                          style: text.titleMedium,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          OptionButton(
                            label: l10n.teamScheduleFree,
                            selected: !_days.containsKey((week, day)),
                            pill: true,
                            onTap: () =>
                                _touch(() => _days.remove((week, day))),
                          ),
                          for (final shift in schedule.shifts)
                            OptionButton(
                              label: shift.name,
                              selected: _days[(week, day)] == shift.id,
                              pill: true,
                              onTap: () =>
                                  _touch(() => _days[(week, day)] = shift.id),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
          if (!typed.valid) ...[
            const SizedBox(height: 8),
            InlineError(l10n.teamScheduleNoDays, small: true),
          ],
        ],
        if (failure != null) ...[
          const SizedBox(height: 14),
          NoticeBanner(text: settingsFailureText(l10n, failure)),
        ],
        const Divider(height: 28, color: AppColors.line),
        Row(
          children: [
            Text(l10n.scheduleFrom, style: hint),
            const SizedBox(width: 12),
            OutlinedButton(
              onPressed: _busy ? null : () => _pickFrom(l10n.scheduleFrom),
              child: Text(dayLabel(locale, _from)),
            ),
            Expanded(
              child: SaveRow(
                saved: _justSaved,
                changed: !typed.sameAs(_saved),
                onSave:
                    _busy ||
                        !typed.valid ||
                        (_own && schedule.shifts.isEmpty) ||
                        typed.sameAs(_saved)
                    ? null
                    : () => _save(typed),
              ),
            ),
          ],
        ),
        if (_affected > 0) ...[
          const SizedBox(height: 12),
          NoticeBanner(
            text: l10n.scheduleAffectedFrom(_affected),
            blocking: false,
          ),
        ],
      ],
    );
  }
}
