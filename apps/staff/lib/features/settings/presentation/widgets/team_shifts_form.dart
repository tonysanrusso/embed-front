import 'package:embed_shared/ui/widgets/inline_error.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/staff_schedule_editor.dart';
import '../../domain/model/settings_failure.dart';
import '../../domain/model/staff_schedule.dart';
import '../../domain/model/week_hours.dart';
import 'schedule_text.dart';
import 'settings_failure_text.dart';
import 'slots_editor.dart';

/// Los turnos del centro: añadir uno, cambiarle el nombre o las horas, o quitarlo. Cada
/// cambio se guarda al momento.
class TeamShiftsForm extends ConsumerStatefulWidget {
  const TeamShiftsForm({
    required this.shifts,
    required this.onChanged,
    super.key,
  });

  final List<WorkShift> shifts;

  /// Han cambiado las horas de un turno: la agenda pinta cuándo trabaja cada cual.
  final VoidCallback onChanged;

  @override
  ConsumerState<TeamShiftsForm> createState() => _TeamShiftsFormState();
}

class _TeamShiftsFormState extends ConsumerState<TeamShiftsForm> {
  static const _newShift = '';
  static const _morning = [OpeningSlot(opens: 9 * 60, closes: 14 * 60)];

  final _name = TextEditingController();

  /// El turno que se está editando: su identificador, o [_newShift] si es uno nuevo.
  String? _editing;
  List<OpeningSlot> _slots = _morning;
  bool _busy = false;
  int _affected = 0;
  SettingsFailure? _failure;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _edit(WorkShift? shift) => setState(() {
    _editing = shift?.id ?? _newShift;
    _name.text = shift?.name ?? '';
    _slots = shift?.slots ?? _morning;
    _failure = null;
    _affected = 0;
  });

  Future<void> _run(
    Future<int> Function(StaffScheduleEditor editor) change,
  ) async {
    setState(() {
      _busy = true;
      _failure = null;
      _affected = 0;
    });
    try {
      _affected = await change(ref.read(staffScheduleEditorProvider));
      _editing = null;
    } on SettingsFailure catch (failure) {
      _failure = failure;
    }
    if (mounted) {
      setState(() => _busy = false);
    }
  }

  Future<void> _save() {
    final id = _editing;
    final name = _name.text.trim();
    return _run((editor) async {
      if (id == null || id == _newShift) {
        await editor.addShift(name, _slots);
        return 0;
      }
      final affected = await editor.saveShift(id, name, _slots);
      widget.onChanged();
      return affected;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final failure = _failure;
    final editing = _editing;
    final canSave =
        !_busy && _name.text.trim().isNotEmpty && slotsValid(_slots);
    final form = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: SizedBox(
            width: 320,
            child: TextField(
              controller: _name,
              onChanged: (_) => setState(() => _failure = null),
              maxLength: 60,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.teamShiftName,
                counterText: '',
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SlotsEditor(
          slots: _slots,
          enabled: !_busy,
          onChanged: (slots) => setState(() {
            _slots = slots;
            _failure = null;
          }),
        ),
        if (!slotsValid(_slots)) ...[
          const SizedBox(height: 6),
          InlineError(l10n.scheduleSlotInvalid, small: true),
        ],
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(
              onPressed: _busy ? null : () => setState(() => _editing = null),
              child: Text(l10n.cancel),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: canSave ? _save : null,
              child: Text(l10n.settingsSave),
            ),
          ],
        ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.teamShiftsHint,
          style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
        ),
        const SizedBox(height: 6),
        for (final shift in widget.shifts) ...[
          const Divider(height: 1, color: AppColors.line),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: editing == shift.id
                ? form
                : Row(
                    spacing: 8,
                    children: [
                      SizedBox(
                        width: 220,
                        child: Text(shift.name, style: text.titleMedium),
                      ),
                      Expanded(
                        child: Text(
                          hoursLabel(shift.slots),
                          style: text.bodyMedium?.copyWith(
                            color: AppColors.inkMuted,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: _busy ? null : () => _edit(shift),
                        child: Text(l10n.teamShiftChange),
                      ),
                      TextButton(
                        onPressed: _busy
                            ? null
                            : () => _run((editor) async {
                                await editor.removeShift(shift.id);
                                return 0;
                              }),
                        child: Text(l10n.teamShiftRemove),
                      ),
                    ],
                  ),
          ),
        ],
        const Divider(height: 1, color: AppColors.line),
        const SizedBox(height: 12),
        if (editing == _newShift)
          form
        else
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton(
              onPressed: _busy ? null : () => _edit(null),
              child: Text(l10n.teamShiftAdd),
            ),
          ),
        if (failure != null) ...[
          const SizedBox(height: 14),
          NoticeBanner(text: settingsFailureText(l10n, failure)),
        ],
        if (_affected > 0) ...[
          const SizedBox(height: 12),
          NoticeBanner(text: l10n.scheduleAffected(_affected), blocking: false),
        ],
      ],
    );
  }
}
