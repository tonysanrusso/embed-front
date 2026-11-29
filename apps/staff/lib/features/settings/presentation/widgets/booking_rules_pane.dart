import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/amount_text.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../core/ui/clock_text.dart';
import '../../../../core/ui/money_text.dart';
import '../../../../core/ui/pickers/time_picker.dart';

import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/center_rules_editor.dart';
import '../../application/settings_ports.dart';
import '../../domain/model/center_rules.dart';
import '../../domain/model/settings_failure.dart';
import 'labeled_button.dart';
import 'save_row.dart';
import 'settings_card.dart';
import 'settings_failure_text.dart';
import 'skip_reasons_card.dart';

/// El apartado «Citas y reservas»: lo que el centro decide de reservar y de faltar, cuánto
/// vale un cuestionario de salud y los motivos para saltarse un paso de una cita.
class BookingRulesPane extends ConsumerWidget {
  const BookingRulesPane({
    required this.clinicalRecord,
    required this.clinicalPhotos,
    required this.currency,
    super.key,
  });

  /// Sin ficha clínica no hay cuestionario de salud.
  final bool clinicalRecord;

  /// Sin fotos clínicas no hay pasos de fotos que saltarse.
  final bool clinicalPhotos;

  /// La moneda del centro, en la que va el adelanto de la regla por faltas.
  final String currency;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(40, 32, 40, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.settingsBookingRules,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 18),
          SettingsCard(
            title: l10n.bookingRulesCard,
            value: ref.watch(bookingRulesProvider),
            onRetry: () => ref.invalidate(bookingRulesProvider),
            builder: (rules) =>
                _BookingRulesForm(rules: rules, currency: currency),
          ),
          if (clinicalRecord) ...[
            const SizedBox(height: 14),
            SettingsCard(
              title: l10n.questionnaireRulesCard,
              value: ref.watch(questionnaireMonthsProvider),
              onRetry: () => ref.invalidate(questionnaireMonthsProvider),
              builder: (months) => _QuestionnaireForm(months: months),
            ),
          ],
          const SizedBox(height: 14),
          SkipReasonsCard(
            clinicalRecord: clinicalRecord,
            clinicalPhotos: clinicalPhotos,
          ),
        ],
      ),
    );
  }
}

class _BookingRulesForm extends ConsumerStatefulWidget {
  const _BookingRulesForm({required this.rules, required this.currency});

  final BookingRules rules;
  final String currency;

  @override
  ConsumerState<_BookingRulesForm> createState() => _BookingRulesFormState();
}

class _BookingRulesFormState extends ConsumerState<_BookingRulesForm> {
  static String _number(int? value) => value == null ? '' : '$value';

  /// Lo que hay guardado: con ello se sabe si algo ha cambiado.
  late BookingRules _saved = widget.rules;
  late int _slot = _saved.slotMinutes;
  late final _late = TextEditingController(
    text: _number(_saved.lateCancellationHours),
  );
  late final _hold = TextEditingController(
    text: _number(_saved.depositHoldHours),
  );
  late bool _noShow = _saved.noShowEnabled;
  late final _count = TextEditingController(text: _number(_saved.noShow.count));
  late final _months = TextEditingController(
    text: _number(_saved.noShow.months),
  );
  late NoShowDepositKind? _kind = _saved.noShow.kind;
  late final _value = TextEditingController(
    text: _saved.noShow.value == null ? '' : numberText(_saved.noShow.value!),
  );
  late bool _reminders = _saved.remindersEnabled;
  late int _reminderMinute = _saved.reminderMinute;
  bool _busy = false;
  bool _justSaved = false;
  SettingsFailure? _failure;

  List<TextEditingController> get _fields => [
    _late,
    _hold,
    _count,
    _months,
    _value,
  ];

  @override
  void initState() {
    super.initState();
    for (final field in _fields) {
      field.addListener(_changed);
    }
  }

  @override
  void dispose() {
    for (final field in _fields) {
      field.dispose();
    }
    super.dispose();
  }

  void _changed() => setState(() {
    _failure = null;
    _justSaved = false;
  });

  /// Lo que se está viendo, tal como se guardaría. Apagada, la regla por faltas conserva
  /// sus datos solo si están completos: a medias no se guardan.
  BookingRules get _typed {
    final noShow = NoShowRule(
      count: int.tryParse(_count.text.trim()),
      months: int.tryParse(_months.text.trim()),
      kind: _kind,
      value: parseAmount(_value.text),
    );
    return BookingRules(
      slotMinutes: _slot,
      lateCancellationHours: int.tryParse(_late.text.trim()),
      depositHoldHours: int.tryParse(_hold.text.trim()),
      noShowEnabled: _noShow,
      noShow: _noShow || noShow.complete ? noShow : const NoShowRule(),
      remindersEnabled: _reminders,
      reminderMinute: _reminderMinute,
    );
  }

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      _saved = await ref
          .read(centerRulesEditorProvider)
          .saveBookingRules(_typed);
      _justSaved = true;
    } on SettingsFailure catch (failure) {
      _failure = failure;
    }
    if (mounted) {
      setState(() => _busy = false);
    }
  }

  Future<void> _pickReminderTime() async {
    final picked = await ref.read(timePickerProvider)(context, _reminderMinute);
    if (picked != null && mounted) {
      _reminderMinute = picked;
      _changed();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final failure = _failure;
    final typed = _typed;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);

    Widget number(TextEditingController controller, String label) => SizedBox(
      width: 240,
      child: TextField(
        controller: controller,
        enabled: !_busy,
        keyboardType: TextInputType.number,
        maxLength: 3,
        decoration: InputDecoration(labelText: label, counterText: ''),
      ),
    );

    Widget block(String title, String hint, List<Widget> children) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(height: 1, color: AppColors.line),
        const SizedBox(height: 12),
        Text(title, style: text.titleMedium),
        const SizedBox(height: 2),
        Text(hint, style: muted),
        const SizedBox(height: 10),
        ...children,
        const SizedBox(height: 12),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        block(l10n.bookingRulesSlot, l10n.bookingRulesSlotHint, [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final step in BookingRules.slotSteps)
                OptionButton(
                  label: l10n.bookingRulesMinutes(step),
                  selected: _slot == step,
                  pill: true,
                  onTap: _busy
                      ? null
                      : () {
                          _slot = step;
                          _changed();
                        },
                ),
            ],
          ),
        ]),
        block(l10n.bookingRulesLate, l10n.bookingRulesLateHint, [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: number(_late, l10n.bookingRulesLateHours),
          ),
        ]),
        block(l10n.bookingRulesHold, l10n.bookingRulesHoldHint, [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: number(_hold, l10n.bookingRulesHoldHours),
          ),
        ]),
        const Divider(height: 1, color: AppColors.line),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: _noShow,
          onChanged: _busy
              ? null
              : (value) {
                  _noShow = value;
                  _changed();
                },
          title: Text(l10n.bookingRulesNoShow, style: text.titleMedium),
          subtitle: Text(l10n.bookingRulesNoShowHint, style: muted),
        ),
        // Sus datos solo se piden si está encendida; entonces hacen falta todos.
        if (_noShow) ...[
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              number(_count, l10n.bookingRulesNoShowCount),
              number(_months, l10n.bookingRulesNoShowMonths),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final kind in NoShowDepositKind.values)
                OptionButton(
                  label: kind == NoShowDepositKind.fixed
                      ? l10n.bookingRulesDepositFixed
                      : l10n.bookingRulesDepositPercent,
                  selected: _kind == kind,
                  pill: true,
                  onTap: _busy
                      ? null
                      : () {
                          _kind = kind;
                          _changed();
                        },
                ),
              if (_kind != null)
                SizedBox(
                  width: 240,
                  child: TextField(
                    controller: _value,
                    enabled: !_busy,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: _kind == NoShowDepositKind.fixed
                          ? l10n.bookingRulesDepositAmount
                          : l10n.bookingRulesDepositShare,
                      suffixText: _kind == NoShowDepositKind.fixed
                          ? currencySymbol(widget.currency)
                          : '%',
                    ),
                  ),
                ),
            ],
          ),
          if (!typed.noShow.complete)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                l10n.bookingRulesNoShowIncomplete,
                style: text.bodyMedium?.copyWith(color: AppColors.warning),
              ),
            ),
          const SizedBox(height: 12),
        ],
        const Divider(height: 1, color: AppColors.line),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: _reminders,
          onChanged: _busy
              ? null
              : (value) {
                  _reminders = value;
                  _changed();
                },
          title: Text(l10n.bookingRulesReminders, style: text.titleMedium),
          subtitle: Text(l10n.bookingRulesRemindersHint, style: muted),
        ),
        if (_reminders) ...[
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: LabeledButton(
              label: l10n.resourceBlockAt,
              value: clockText(_reminderMinute),
              onPressed: _busy ? null : _pickReminderTime,
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (failure != null) ...[
          NoticeBanner(text: settingsFailureText(l10n, failure)),
          const SizedBox(height: 12),
        ],
        SaveRow(
          saved: _justSaved,
          changed: typed != _saved,
          onSave: _busy || !typed.valid || typed == _saved ? null : _save,
        ),
      ],
    );
  }
}

class _QuestionnaireForm extends ConsumerStatefulWidget {
  const _QuestionnaireForm({required this.months});

  final int months;

  @override
  ConsumerState<_QuestionnaireForm> createState() => _QuestionnaireFormState();
}

class _QuestionnaireFormState extends ConsumerState<_QuestionnaireForm> {
  late int _saved = widget.months;
  late final _months = TextEditingController(text: '$_saved');
  bool _busy = false;
  bool _justSaved = false;
  SettingsFailure? _failure;

  @override
  void initState() {
    super.initState();
    _months.addListener(
      () => setState(() {
        _failure = null;
        _justSaved = false;
      }),
    );
  }

  @override
  void dispose() {
    _months.dispose();
    super.dispose();
  }

  Future<void> _save(int months) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      _saved = await ref
          .read(centerRulesEditorProvider)
          .saveQuestionnaireMonths(months);
      _justSaved = true;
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
    final failure = _failure;
    final typed = int.tryParse(_months.text.trim());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.questionnaireRulesHint,
          style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
        ),
        const SizedBox(height: 12),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: SizedBox(
            width: 240,
            child: TextField(
              controller: _months,
              enabled: !_busy,
              keyboardType: TextInputType.number,
              maxLength: 3,
              decoration: InputDecoration(
                labelText: l10n.questionnaireRulesMonths,
                counterText: '',
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (failure != null) ...[
          NoticeBanner(text: settingsFailureText(l10n, failure)),
          const SizedBox(height: 12),
        ],
        SaveRow(
          saved: _justSaved,
          changed: typed != _saved,
          onSave:
              _busy ||
                  typed == null ||
                  !validQuestionnaireMonths(typed) ||
                  typed == _saved
              ? null
              : () => _save(typed),
        ),
      ],
    );
  }
}
