import 'package:embed_shared/ui/widgets/nudge.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/amount_text.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/cash_settings_editor.dart';
import '../../application/settings_ports.dart';
import '../../domain/model/accepted_method.dart';
import '../../domain/model/cash_rules.dart';
import '../../domain/model/settings_failure.dart';
import 'save_row.dart';
import 'settings_card.dart';
import 'settings_failure_text.dart';

/// El apartado «Caja y métodos de pago»: con qué se puede pagar en el centro y las reglas
/// de su caja. Los métodos se encienden y se apagan al momento; las reglas, con su botón.
class CashSettingsPane extends ConsumerWidget {
  const CashSettingsPane({required this.onMethodsChanged, super.key});

  /// Ha cambiado con qué se puede pagar: quien lo tuviera leído ya no está al día.
  final VoidCallback onMethodsChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(40, 32, 40, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.settingsCash,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 18),
          SettingsCard(
            title: l10n.cashSettingsMethods,
            value: ref.watch(acceptedMethodsProvider),
            onRetry: () => ref.invalidate(acceptedMethodsProvider),
            builder: (methods) =>
                _Methods(methods: methods, onChanged: onMethodsChanged),
          ),
          const SizedBox(height: 14),
          SettingsCard(
            title: l10n.settingsGroupRules,
            value: ref.watch(cashRulesProvider),
            onRetry: () => ref.invalidate(cashRulesProvider),
            builder: (rules) => _RulesForm(rules: rules),
          ),
        ],
      ),
    );
  }
}

/// Los métodos de pago, cada uno con su interruptor.
class _Methods extends ConsumerStatefulWidget {
  const _Methods({required this.methods, required this.onChanged});

  final List<AcceptedMethod> methods;
  final VoidCallback onChanged;

  @override
  ConsumerState<_Methods> createState() => _MethodsState();
}

class _MethodsState extends ConsumerState<_Methods> {
  bool _busy = false;
  SettingsFailure? _failure;

  Future<void> _set(AcceptedMethod method, bool enabled) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      await ref
          .read(cashSettingsEditorProvider)
          .setMethod(method.id, enabled: enabled);
      widget.onChanged();
    } on SettingsFailure catch (failure) {
      _failure = failure;
    }
    if (mounted) {
      setState(() => _busy = false);
    }
  }

  Future<void> _move(AcceptedMethod method, {required bool up}) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      await ref
          .read(cashSettingsEditorProvider)
          .moveMethod(widget.methods, method, up: up);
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
    final failure = _failure;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(
            l10n.cashSettingsMethodsOrder,
            style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
          ),
        ),
        for (final (index, method) in widget.methods.indexed)
          Row(
            children: [
              // Arriba el que más se usa: es el primero que la caja ofrece.
              IconButton(
                tooltip: l10n.listMoveUp(method.name),
                onPressed: _busy || index == 0
                    ? null
                    : () => _move(method, up: true),
                icon: const Icon(Icons.arrow_upward),
              ),
              IconButton(
                tooltip: l10n.listMoveDown(method.name),
                onPressed: _busy || index == widget.methods.length - 1
                    ? null
                    : () => _move(method, up: false),
                icon: const Icon(Icons.arrow_downward),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Wrap(
                  spacing: 10,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      method.name,
                      style: text.titleMedium?.copyWith(
                        color: method.enabled ? null : AppColors.inkMuted,
                      ),
                    ),
                    if (!method.enabled)
                      StatusTag(l10n.statusDisabled, tone: StatusTone.inactive),
                  ],
                ),
              ),
              Switch(
                value: method.enabled,
                // El centro tiene que poder cobrar de alguna forma.
                onChanged: _busy || widget.methods.isLastEnabled(method)
                    ? null
                    : (enabled) => _set(method, enabled),
              ),
            ],
          ),
        if (widget.methods.where((method) => method.enabled).length == 1)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              l10n.cashSettingsMethodsHint,
              style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
            ),
          ),
        if (failure != null) ...[
          const SizedBox(height: 12),
          NoticeBanner(text: settingsFailureText(l10n, failure)),
        ],
      ],
    );
  }
}

/// Las reglas de caja, que se guardan todas a la vez.
class _RulesForm extends ConsumerStatefulWidget {
  const _RulesForm({required this.rules});

  final CashRules rules;

  @override
  ConsumerState<_RulesForm> createState() => _RulesFormState();
}

class _RulesFormState extends ConsumerState<_RulesForm> {
  /// Lo que hay guardado: con ello se sabe si algo ha cambiado.
  late CashRules _saved = widget.rules;
  late final _percent = TextEditingController(
    text: numberText(_saved.discountLimitPercent),
  );
  late final _months = TextEditingController(
    text: _saved.creditExpiryMonths?.toString() ?? '',
  );
  late LateDepositPolicy _lateDeposit = _saved.lateDeposit;
  late bool _expires = _saved.creditExpiryMonths != null;
  bool _busy = false;
  bool _justSaved = false;
  SettingsFailure? _failure;

  @override
  void dispose() {
    _percent.dispose();
    _months.dispose();
    super.dispose();
  }

  /// Lo escrito, si se puede guardar así.
  CashRules? get _typed {
    final percent = parseAmount(_percent.text);
    final months = _expires ? int.tryParse(_months.text.trim()) : null;
    if (percent == null || (_expires && months == null)) {
      return null;
    }
    final rules = CashRules(
      discountLimitPercent: percent,
      lateDeposit: _lateDeposit,
      creditExpiryMonths: months,
    );
    return rules.valid ? rules : null;
  }

  void _touch(VoidCallback change) => setState(() {
    change();
    _failure = null;
    _justSaved = false;
  });

  Future<void> _save(CashRules rules) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      _saved = await ref.read(cashSettingsEditorProvider).saveRules(rules);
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
    final typed = _typed;
    final failure = _failure;
    final percent = parseAmount(_percent.text);
    final months = int.tryParse(_months.text.trim());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.cashSettingsDiscount, style: text.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    l10n.cashSettingsDiscountHint,
                    style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            SizedBox(
              width: 150,
              child: FieldNudge(
                child: TextField(
                  controller: _percent,
                  onChanged: (_) => _touch(() {}),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.cashSettingsDiscountLabel,
                    suffixText: '%',
                    // En rojo solo lo escrito que no vale; vacío, basta con no dejar guardar.
                    errorText:
                        _percent.text.trim().isNotEmpty &&
                            (percent == null || percent > 100)
                        ? l10n.cashSettingsPercentInvalid
                        : null,
                  ),
                ),
              ),
            ),
          ],
        ),
        const Divider(height: 28, color: AppColors.line),
        Text(l10n.cashSettingsLate, style: text.titleMedium),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final policy in LateDepositPolicy.values)
              OptionButton(
                label: switch (policy) {
                  LateDepositPolicy.retain => l10n.cashSettingsLateRetain,
                  LateDepositPolicy.credit => l10n.cashSettingsLateCredit,
                },
                selected: _lateDeposit == policy,
                pill: true,
                onTap: () => _touch(() => _lateDeposit = policy),
              ),
          ],
        ),
        const Divider(height: 28, color: AppColors.line),
        Text(l10n.cashSettingsCredit, style: text.titleMedium),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.start,
          children: [
            OptionButton(
              label: l10n.cashSettingsCreditForever,
              selected: !_expires,
              pill: true,
              onTap: () => _touch(() => _expires = false),
            ),
            OptionButton(
              label: l10n.cashSettingsCreditExpires,
              selected: _expires,
              pill: true,
              onTap: () => _touch(() => _expires = true),
            ),
            if (_expires)
              SizedBox(
                width: 170,
                child: FieldNudge(
                  child: TextField(
                    controller: _months,
                    onChanged: (_) => _touch(() {}),
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.cashSettingsMonths,
                      helperText: l10n.cashSettingsMonthsRange(
                        CashRules.maxExpiryMonths,
                      ),
                      errorText:
                          _months.text.trim().isNotEmpty &&
                              (months == null ||
                                  months < 1 ||
                                  months > CashRules.maxExpiryMonths)
                          ? l10n.cashSettingsMonthsRange(
                              CashRules.maxExpiryMonths,
                            )
                          : null,
                    ),
                  ),
                ),
              ),
          ],
        ),
        if (failure != null) ...[
          const SizedBox(height: 14),
          NoticeBanner(text: settingsFailureText(l10n, failure)),
        ],
        const SizedBox(height: 18),
        SaveRow(
          saved: _justSaved,
          changed: typed != _saved,
          onSave: _busy || typed == null || typed == _saved
              ? null
              : () => _save(typed),
        ),
      ],
    );
  }
}
