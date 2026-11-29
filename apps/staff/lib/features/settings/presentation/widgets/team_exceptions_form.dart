import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../core/ui/clock_text.dart';

import 'package:embed_shared/ui/pickers/date_picker.dart';

import '../../../../core/ui/pickers/time_picker.dart';

import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/settings_ports.dart';
import '../../application/staff_schedule_editor.dart';
import '../../domain/model/settings_failure.dart';
import '../../domain/model/staff_exception.dart';
import '../../domain/model/staff_schedule.dart';
import '../../domain/model/week_hours.dart';
import 'labeled_button.dart';
import 'schedule_text.dart';
import 'settings_failure_text.dart';

/// Qué le pasa esos días: no viene, hace otro turno o hace un rato de más.
enum _What { away, otherShift, extra }

/// Lo que se sale del horario de una profesional unos días: las ausencias y los cambios
/// que le quedan por delante, y apuntar uno nuevo. Cada cambio se guarda al momento.
class TeamExceptionsForm extends ConsumerStatefulWidget {
  const TeamExceptionsForm({
    required this.employeeId,
    required this.exceptions,
    required this.onChanged,
    super.key,
  });

  final String employeeId;
  final StaffExceptions exceptions;

  /// Ha cambiado cuándo trabaja: la agenda lo pinta.
  final VoidCallback onChanged;

  @override
  ConsumerState<TeamExceptionsForm> createState() => _TeamExceptionsFormState();
}

class _TeamExceptionsFormState extends ConsumerState<TeamExceptionsForm> {
  /// El rato de más mientras no se diga otra cosa: dos horas al final de la tarde.
  static const _evening = OpeningSlot(opens: 18 * 60, closes: 20 * 60);

  final _reason = TextEditingController();

  /// Se está apuntando uno.
  bool _adding = false;
  _What _what = _What.away;
  StaffExceptionKind _absence = StaffExceptionKind.vacation;
  String? _shiftId;
  OpeningSlot _extra = _evening;
  late DateTime _from = widget.exceptions.today;
  late DateTime _to = widget.exceptions.today;
  bool _busy = false;
  SettingsFailure? _failure;

  /// Citas ya reservadas que el último cambio deja fuera.
  int _affected = 0;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  void _start() => setState(() {
    _adding = true;
    _what = _What.away;
    _absence = StaffExceptionKind.vacation;
    _shiftId = null;
    _extra = _evening;
    _from = widget.exceptions.today;
    _to = widget.exceptions.today;
    _reason.clear();
    _failure = null;
    _affected = 0;
  });

  /// Lo elegido, tal como se apuntaría.
  StaffExceptionData get _typed {
    final reason = _reason.text.trim().isEmpty ? null : _reason.text.trim();
    return switch (_what) {
      _What.away => StaffExceptionData(
        from: _from,
        to: _to,
        kind: _absence,
        reason: reason,
      ),
      _What.otherShift => StaffExceptionData(
        from: _from,
        to: _to,
        kind: StaffExceptionKind.shiftChange,
        shiftId: _shiftId,
        reason: reason,
      ),
      // Un rato de más es de un solo día.
      _What.extra => StaffExceptionData(
        from: _from,
        to: _from,
        kind: StaffExceptionKind.extraHours,
        extra: _extra,
        reason: reason,
      ),
    };
  }

  Future<void> _pickDay(String title, {required bool first}) async {
    final picked = await ref.read(datePickerProvider)(
      context,
      title: title,
      initial: first ? _from : _to,
      first: first ? widget.exceptions.today : _from,
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() {
      if (first) {
        _from = picked;
        // Un periodo no acaba antes de empezar.
        if (_to.isBefore(picked)) {
          _to = picked;
        }
      } else {
        _to = picked;
      }
      _failure = null;
    });
  }

  Future<void> _pickTime({required bool opens}) async {
    final picked = await ref.read(timePickerProvider)(
      context,
      opens ? _extra.opens : _extra.closes,
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() {
      _extra = opens
          ? OpeningSlot(opens: picked, closes: _extra.closes)
          : OpeningSlot(opens: _extra.opens, closes: picked);
      _failure = null;
    });
  }

  Future<void> _run(
    Future<int> Function(StaffScheduleEditor editor) change,
  ) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      _affected = await change(ref.read(staffScheduleEditorProvider));
      _adding = false;
      widget.onChanged();
    } on SettingsFailure catch (failure) {
      _failure = failure;
    }
    if (mounted) {
      setState(() => _busy = false);
    }
  }

  String _absenceLabel(AppLocalizations l10n, StaffExceptionKind kind) =>
      switch (kind) {
        StaffExceptionKind.leave => l10n.teamExceptionLeave,
        StaffExceptionKind.dayOff => l10n.teamExceptionDayOff,
        _ => l10n.teamExceptionVacation,
      };

  /// Lo que pasa esos días, en una línea.
  String _describe(
    AppLocalizations l10n,
    StaffExceptionData data,
    List<WorkShift> shifts,
  ) {
    if (data.extra case final extra?) {
      return l10n.teamExceptionExtraHours(hoursLabel([extra]));
    }
    if (data.kind != StaffExceptionKind.shiftChange) {
      return _absenceLabel(l10n, data.kind);
    }
    // Un turno que ya se quitó no tiene nombre que enseñar.
    final shift = shifts.where((shift) => shift.id == data.shiftId).firstOrNull;
    return shift == null
        ? l10n.teamExceptionOtherShift
        : l10n.teamExceptionShift(shift.name);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final loaded = ref.watch(workShiftsProvider);
    final shifts = loaded.hasValue ? loaded.requireValue : const <WorkShift>[];
    final upcoming = widget.exceptions.upcoming;
    final failure = _failure;
    final typed = _typed;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (upcoming.isEmpty)
          Text(l10n.teamExceptionsNone, style: muted)
        else
          for (final (index, exception) in upcoming.indexed) ...[
            if (index > 0) const Divider(height: 1, color: AppColors.line),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  SizedBox(
                    width: 200,
                    child: Text(
                      rangeLabel(
                        locale,
                        exception.data.from,
                        exception.data.to,
                      ),
                      style: text.titleMedium,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Que no venga pide cubrir sus citas; las horas de más quedan
                        // apuntadas; otro turno es solo un cambio.
                        StatusTag(
                          _describe(l10n, exception.data, shifts),
                          tone: exception.data.kind.absence
                              ? StatusTone.attention
                              : exception.data.extra != null
                              ? StatusTone.info
                              : StatusTone.neutral,
                        ),
                        if (exception.data.reason case final reason?) ...[
                          const SizedBox(height: 4),
                          Text(reason, style: muted),
                        ],
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () => _run((editor) async {
                            await editor.removeException(
                              widget.employeeId,
                              exception.id,
                            );
                            return 0;
                          }),
                    child: Text(l10n.scheduleDistinctRemove),
                  ),
                ],
              ),
            ),
          ],
        const SizedBox(height: 12),
        if (!_adding)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton(
              onPressed: _busy ? null : _start,
              child: Text(l10n.teamExceptionAdd),
            ),
          )
        else ...[
          const Divider(height: 24, color: AppColors.line),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OptionButton(
                label: l10n.teamExceptionAway,
                selected: _what == _What.away,
                pill: true,
                onTap: () => setState(() => _what = _What.away),
              ),
              // Sin turnos definidos no hay otro turno que hacer.
              if (shifts.isNotEmpty)
                OptionButton(
                  label: l10n.teamExceptionOtherShift,
                  selected: _what == _What.otherShift,
                  pill: true,
                  onTap: () => setState(() => _what = _What.otherShift),
                ),
              OptionButton(
                label: l10n.teamExceptionExtra,
                selected: _what == _What.extra,
                pill: true,
                onTap: () => setState(() => _what = _What.extra),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_what == _What.away)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final kind in const [
                  StaffExceptionKind.vacation,
                  StaffExceptionKind.leave,
                  StaffExceptionKind.dayOff,
                ])
                  OptionButton(
                    label: _absenceLabel(l10n, kind),
                    selected: _absence == kind,
                    pill: true,
                    onTap: () => setState(() => _absence = kind),
                  ),
              ],
            )
          else if (_what == _What.otherShift)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final shift in shifts)
                  OptionButton(
                    label: shift.name,
                    selected: _shiftId == shift.id,
                    pill: true,
                    onTap: () => setState(() => _shiftId = shift.id),
                  ),
              ],
            ),
          if (_what != _What.extra) const SizedBox(height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              LabeledButton(
                label: _what == _What.extra
                    ? l10n.scheduleDay
                    : l10n.scheduleFrom,
                value: dayLabel(locale, _from),
                onPressed: _busy
                    ? null
                    : () => _pickDay(
                        _what == _What.extra
                            ? l10n.scheduleDay
                            : l10n.scheduleFrom,
                        first: true,
                      ),
              ),
              if (_what == _What.extra) ...[
                LabeledButton(
                  label: l10n.teamExceptionExtraFrom,
                  value: clockText(_extra.opens),
                  onPressed: _busy ? null : () => _pickTime(opens: true),
                ),
                LabeledButton(
                  label: l10n.teamExceptionExtraTo,
                  value: clockText(_extra.closes),
                  onPressed: _busy ? null : () => _pickTime(opens: false),
                ),
              ] else
                LabeledButton(
                  label: l10n.scheduleTo,
                  value: dayLabel(locale, _to),
                  onPressed: _busy
                      ? null
                      : () => _pickDay(l10n.scheduleTo, first: false),
                ),
            ],
          ),
          if (_what == _What.extra && !_extra.valid)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                l10n.teamExceptionExtraInvalid,
                style: text.bodyMedium?.copyWith(color: AppColors.danger),
              ),
            ),
          const SizedBox(height: 14),
          TextField(
            controller: _reason,
            maxLength: 300,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.scheduleReason,
              counterText: '',
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: _busy ? null : () => setState(() => _adding = false),
                child: Text(l10n.cancel),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: _busy || !typed.valid
                    ? null
                    // Se lee al pulsar: el motivo se puede haber escrito lo último.
                    : () => _run(
                        (editor) =>
                            editor.addException(widget.employeeId, _typed),
                      ),
                child: Text(l10n.scheduleDistinctConfirm),
              ),
            ],
          ),
        ],
        if (failure != null) ...[
          const SizedBox(height: 12),
          NoticeBanner(text: settingsFailureText(l10n, failure)),
        ],
        if (_affected > 0) ...[
          const SizedBox(height: 12),
          NoticeBanner(
            text: l10n.scheduleAffectedInDays(_affected),
            blocking: false,
          ),
        ],
      ],
    );
  }
}
