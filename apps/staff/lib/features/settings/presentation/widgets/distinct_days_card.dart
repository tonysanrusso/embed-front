import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import 'package:embed_shared/ui/pickers/date_picker.dart';

import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/schedule_editor.dart';
import '../../domain/model/distinct_day.dart';
import '../../domain/model/settings_failure.dart';
import '../../domain/model/week_hours.dart';
import 'labeled_button.dart';
import 'schedule_text.dart';
import 'settings_failure_text.dart';
import 'slots_editor.dart';

/// Los días que no siguen la semana: los que hay por delante, y cómo añadir otro. Un día
/// distinto o está cerrado (un día o un periodo) o abre con un horario propio.
class DistinctDaysCard extends ConsumerStatefulWidget {
  const DistinctDaysCard({
    required this.days,
    required this.onChanged,
    super.key,
  });

  final DistinctDays days;

  /// Ha cambiado cuándo abre el centro.
  final VoidCallback onChanged;

  @override
  ConsumerState<DistinctDaysCard> createState() => _DistinctDaysCardState();
}

class _DistinctDaysCardState extends ConsumerState<DistinctDaysCard> {
  /// Lo que abre un día con horario propio mientras no se diga otra cosa: una mañana.
  static const _morning = [OpeningSlot(opens: 9 * 60, closes: 14 * 60)];

  final _reason = TextEditingController();

  /// Se está añadiendo uno.
  bool _adding = false;
  bool _closes = true;
  late DateTime _from = widget.days.today;
  late DateTime _to = widget.days.today;
  List<OpeningSlot> _slots = _morning;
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
    _closes = true;
    _from = widget.days.today;
    _to = widget.days.today;
    _slots = _morning;
    _reason.clear();
    _failure = null;
    _affected = 0;
  });

  Future<void> _pickDay(String title, {required bool first}) async {
    final picked = await ref.read(datePickerProvider)(
      context,
      title: title,
      initial: first ? _from : _to,
      first: first ? widget.days.today : _from,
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

  Future<void> _run(Future<int> Function(ScheduleEditor editor) change) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      _affected = await change(ref.read(scheduleEditorProvider));
      _adding = false;
      widget.onChanged();
    } on SettingsFailure catch (failure) {
      _failure = failure;
    }
    if (mounted) {
      setState(() => _busy = false);
    }
  }

  Future<void> _add() {
    final reason = _reason.text.trim().isEmpty ? null : _reason.text.trim();
    return _run(
      (editor) => _closes
          ? editor.addClosure(from: _from, to: _to, reason: reason)
          : editor.saveSpecialDay(day: _from, slots: _slots, reason: reason),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final days = widget.days;
    final failure = _failure;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (days.upcoming.isEmpty)
          Text(l10n.scheduleDistinctNone, style: muted)
        else
          for (final (index, day) in days.upcoming.indexed) ...[
            if (index > 0) const Divider(height: 1, color: AppColors.line),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  SizedBox(
                    width: 200,
                    child: Text(
                      rangeLabel(locale, day.from, day.to),
                      style: text.titleMedium,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (day.closed)
                          StatusTag(
                            l10n.scheduleClosed,
                            tone: StatusTone.inactive,
                          )
                        else
                          StatusTag(
                            l10n.scheduleDistinctOpens(hoursLabel(day.slots)),
                            tone: StatusTone.info,
                          ),
                        if (day.reason case final reason?) ...[
                          const SizedBox(height: 4),
                          Text(reason, style: muted),
                        ],
                        if (days.shadowed(day))
                          Text(l10n.scheduleDistinctShadowed, style: muted),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () => _run((editor) async {
                            await editor.removeDistinctDay(day);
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
              child: Text(l10n.scheduleDistinctAdd),
            ),
          )
        else ...[
          const Divider(height: 24, color: AppColors.line),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OptionButton(
                label: l10n.scheduleDistinctKindClosed,
                selected: _closes,
                pill: true,
                onTap: () => setState(() => _closes = true),
              ),
              OptionButton(
                label: l10n.scheduleDistinctKindHours,
                selected: !_closes,
                pill: true,
                // Un horario propio es de un solo día.
                onTap: () => setState(() {
                  _closes = false;
                  _to = _from;
                }),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              LabeledButton(
                label: _closes ? l10n.scheduleFrom : l10n.scheduleDay,
                value: dayLabel(locale, _from),
                onPressed: _busy
                    ? null
                    : () => _pickDay(
                        _closes ? l10n.scheduleFrom : l10n.scheduleDay,
                        first: true,
                      ),
              ),
              if (_closes)
                LabeledButton(
                  label: l10n.scheduleTo,
                  value: dayLabel(locale, _to),
                  onPressed: _busy
                      ? null
                      : () => _pickDay(l10n.scheduleTo, first: false),
                )
              else
                SlotsEditor(
                  slots: _slots,
                  enabled: !_busy,
                  onChanged: (slots) => setState(() {
                    _slots = slots;
                    _failure = null;
                  }),
                ),
            ],
          ),
          if (!_closes && !slotsValid(_slots))
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                l10n.scheduleSlotInvalid,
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
                onPressed: _busy || (!_closes && !slotsValid(_slots))
                    ? null
                    : _add,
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
