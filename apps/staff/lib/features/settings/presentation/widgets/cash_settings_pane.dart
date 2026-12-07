import 'package:embed_shared/ui/widgets/nudge.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/printing/ticket_printing.dart';
import '../../../../core/ui/amount_text.dart';
import '../../../../core/ui/money_text.dart';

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
import '../../domain/model/ticket_printer_setup.dart';
import 'save_row.dart';
import 'settings_card.dart';
import 'settings_failure_text.dart';

/// El apartado «Caja y métodos de pago»: con qué se puede pagar en el centro y lo que
/// cuesta cobrar con cada método, las reglas de su caja y su impresora de tickets. Los
/// métodos se encienden y se apagan al momento; lo demás, con su botón.
class CashSettingsPane extends ConsumerWidget {
  const CashSettingsPane({
    required this.currency,
    required this.onMethodsChanged,
    super.key,
  });

  /// La moneda del centro, por su código.
  final String currency;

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
            builder: (methods) => _Methods(
              methods: methods,
              currency: currency,
              onChanged: onMethodsChanged,
            ),
          ),
          const SizedBox(height: 14),
          SettingsCard(
            title: l10n.settingsGroupRules,
            value: ref.watch(cashRulesProvider),
            onRetry: () => ref.invalidate(cashRulesProvider),
            builder: (rules) => _RulesForm(rules: rules),
          ),
          const SizedBox(height: 14),
          SettingsCard(
            title: l10n.ticketPrinterCard,
            value: ref.watch(ticketPrinterSetupProvider),
            onRetry: () => ref.invalidate(ticketPrinterSetupProvider),
            builder: (printer) => _PrinterForm(printer: printer),
          ),
        ],
      ),
    );
  }
}

/// Los métodos de pago, cada uno con su interruptor y, salvo el efectivo, su comisión.
class _Methods extends ConsumerStatefulWidget {
  const _Methods({
    required this.methods,
    required this.currency,
    required this.onChanged,
  });

  final List<AcceptedMethod> methods;
  final String currency;
  final VoidCallback onChanged;

  @override
  ConsumerState<_Methods> createState() => _MethodsState();
}

class _MethodsState extends ConsumerState<_Methods> {
  bool _busy = false;
  SettingsFailure? _failure;

  /// El método cuya comisión se está cambiando, si hay alguno.
  String? _editingFee;

  Future<void> _setFee(AcceptedMethod method, MethodFee fee) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      await ref.read(cashSettingsEditorProvider).setMethodFee(method.id, fee);
      _editingFee = null;
    } on SettingsFailure catch (failure) {
      _failure = failure;
    }
    if (mounted) {
      setState(() => _busy = false);
    }
  }

  /// La comisión de un método, como se lee: «Comisión 2.5 % + S/ 0.30 por cobro».
  String _feeText(AppLocalizations l10n, MethodFee fee) => fee.isNone
      ? l10n.cashSettingsFeeNone
      : l10n.cashSettingsFee(
          [
            if (fee.percent > 0)
              l10n.cashSettingsFeePercent(numberText(fee.percent)),
            if (fee.fixed > 0)
              l10n.cashSettingsFeeFixed(moneyText(fee.fixed, widget.currency)),
          ].join(' + '),
        );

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
        for (final (index, method) in widget.methods.indexed) ...[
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
                    // El efectivo no pasa por nadie: ni tiene comisión ni la ofrece.
                    if (!method.cash)
                      Text(
                        _feeText(l10n, method.fee),
                        style: text.bodyMedium?.copyWith(
                          color: AppColors.inkMuted,
                        ),
                      ),
                  ],
                ),
              ),
              if (!method.cash && _editingFee != method.id)
                TextButton(
                  onPressed: _busy
                      ? null
                      : () => setState(() {
                          _editingFee = method.id;
                          _failure = null;
                        }),
                  child: Text(l10n.cashSettingsFeeChange),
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
          if (_editingFee == method.id)
            _FeeForm(
              // Otra comisión, otro formulario: no arrastra lo escrito para la anterior.
              key: ValueKey(method.id),
              fee: method.fee,
              currency: widget.currency,
              busy: _busy,
              onSave: (fee) => _setFee(method, fee),
              onCancel: () => setState(() {
                _editingFee = null;
                _failure = null;
              }),
            ),
        ],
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

/// Los dos campos de la comisión de un método, con un ejemplo que se calcula mientras se
/// escribe: así se ve que el número está bien puesto.
class _FeeForm extends StatefulWidget {
  const _FeeForm({
    required this.fee,
    required this.currency,
    required this.busy,
    required this.onSave,
    required this.onCancel,
    super.key,
  });

  /// La que hay guardada.
  final MethodFee fee;
  final String currency;
  final bool busy;
  final ValueChanged<MethodFee> onSave;
  final VoidCallback onCancel;

  @override
  State<_FeeForm> createState() => _FeeFormState();
}

class _FeeFormState extends State<_FeeForm> {
  /// El cobro del ejemplo.
  static const _sample = 100.0;

  late final _percent = TextEditingController(
    text: widget.fee.percent > 0 ? numberText(widget.fee.percent) : '',
  );
  late final _fixed = TextEditingController(
    text: widget.fee.fixed > 0 ? numberText(widget.fee.fixed) : '',
  );

  @override
  void dispose() {
    _percent.dispose();
    _fixed.dispose();
    super.dispose();
  }

  /// Lo escrito en un campo: vacío es que no hay; `null`, que no es un número.
  static double? _read(TextEditingController field) =>
      field.text.trim().isEmpty ? 0 : parseAmount(field.text);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final percent = _read(_percent);
    final fixed = _read(_fixed);
    final percentValid = percent != null && percent <= MethodFee.maxPercent;
    final typed = percentValid && fixed != null
        ? MethodFee(percent: percent, fixed: fixed)
        : null;
    final changed = typed != widget.fee;
    return Padding(
      // A la altura del nombre del método, pasadas las flechas.
      padding: const EdgeInsets.fromLTRB(104, 4, 0, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.cashSettingsFeeHint, style: muted),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              SizedBox(
                width: 150,
                child: FieldNudge(
                  child: TextField(
                    controller: _percent,
                    onChanged: (_) => setState(() {}),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: l10n.cashSettingsFeePercentLabel,
                      suffixText: '%',
                      errorText: percentValid
                          ? null
                          : l10n.cashSettingsFeePercentInvalid(
                              numberText(MethodFee.maxPercent),
                            ),
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: 220,
                child: FieldNudge(
                  child: TextField(
                    controller: _fixed,
                    onChanged: (_) => setState(() {}),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: l10n.cashSettingsFeeFixedLabel,
                      prefixText: '${currencySymbol(widget.currency)} ',
                      errorText: fixed == null
                          ? l10n.cashSettingsFeeFixedInvalid
                          : null,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (typed != null) ...[
            const SizedBox(height: 12),
            Text(
              typed.isNone
                  ? l10n.cashSettingsFeeExampleNone
                  : l10n.cashSettingsFeeExample(
                      moneyText(_sample, widget.currency),
                      moneyText(_sample - typed.of(_sample), widget.currency),
                    ),
              style: text.bodyMedium,
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              TextButton(
                onPressed: widget.busy ? null : widget.onCancel,
                child: Text(l10n.cancel),
              ),
              Expanded(
                child: SaveRow(
                  saved: false,
                  changed: changed,
                  onSave: widget.busy || typed == null || !changed
                      ? null
                      : () => widget.onSave(typed),
                ),
              ),
            ],
          ),
        ],
      ),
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

/// La impresora de tickets del centro: si tiene, con qué rollo, dónde está en la red y si
/// el ticket sale solo al cobrar. Se guarda todo a la vez, y se puede probar antes.
class _PrinterForm extends ConsumerStatefulWidget {
  const _PrinterForm({required this.printer});

  /// La que hay guardada; `null` si el centro no tiene.
  final TicketPrinterSetup? printer;

  @override
  ConsumerState<_PrinterForm> createState() => _PrinterFormState();
}

class _PrinterFormState extends ConsumerState<_PrinterForm> {
  /// Lo que hay guardado: con ello se sabe si algo ha cambiado.
  late TicketPrinterSetup? _saved = widget.printer;
  late PrinterRoll? _roll = _saved?.roll;
  late final _host = TextEditingController(text: _saved?.host ?? '');
  late bool _onCharge = _saved?.printOnCharge ?? false;
  bool _busy = false;
  bool _justSaved = false;
  SettingsFailure? _failure;

  /// Se está imprimiendo la prueba; y si la última no salió.
  bool _printing = false;
  bool _notPrinted = false;

  @override
  void dispose() {
    _host.dispose();
    super.dispose();
  }

  /// La dirección escrita vale: no hay ninguna, o tiene forma de serlo.
  bool get _hostValid {
    final host = _host.text.trim();
    return host.isEmpty || TicketPrinterSetup.isHost(host);
  }

  /// La impresora tal como está escrita; `null` si se ha dejado al centro sin ella. Solo
  /// vale si la dirección vale.
  TicketPrinterSetup? get _typed {
    final roll = _roll;
    if (roll == null) {
      return null;
    }
    final host = _host.text.trim();
    return TicketPrinterSetup(
      roll: roll,
      host: host.isEmpty ? null : host,
      printOnCharge: _onCharge,
    );
  }

  void _touch(VoidCallback change) => setState(() {
    change();
    _failure = null;
    _justSaved = false;
    _notPrinted = false;
  });

  Future<void> _save(TicketPrinterSetup? printer) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      await ref.read(cashSettingsEditorProvider).saveTicketPrinter(printer);
      _saved = printer;
      _justSaved = true;
    } on SettingsFailure catch (failure) {
      _failure = failure;
    }
    if (mounted) {
      setState(() => _busy = false);
    }
  }

  Future<void> _printSample(TicketPrinterSetup printer) async {
    setState(() {
      _printing = true;
      _failure = null;
      _notPrinted = false;
    });
    try {
      await ref.read(cashSettingsEditorProvider).printSample(printer);
    } on SettingsFailure catch (failure) {
      _failure = failure;
    } on TicketNotPrinted {
      _notPrinted = true;
    }
    if (mounted) {
      setState(() => _printing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final typed = _typed;
    final valid = typed == null || _hostValid;
    // Una dirección que no vale nunca es la guardada: también cuenta como cambio.
    final changed = typed != _saved;
    final failure = _failure;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.ticketPrinterHint, style: muted),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OptionButton(
              label: l10n.ticketPrinterNone,
              selected: _roll == null,
              pill: true,
              onTap: () => _touch(() => _roll = null),
            ),
            for (final roll in PrinterRoll.values)
              OptionButton(
                label: switch (roll) {
                  PrinterRoll.mm58 => l10n.ticketPrinterRoll58,
                  PrinterRoll.mm80 => l10n.ticketPrinterRoll80,
                },
                selected: _roll == roll,
                pill: true,
                onTap: () => _touch(() => _roll = roll),
              ),
          ],
        ),
        if (typed != null) ...[
          const Divider(height: 28, color: AppColors.line),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.ticketPrinterHost, style: text.titleMedium),
                    const SizedBox(height: 2),
                    Text(l10n.ticketPrinterHostHint, style: muted),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              SizedBox(
                width: 220,
                child: FieldNudge(
                  child: TextField(
                    controller: _host,
                    onChanged: (_) => _touch(() {}),
                    keyboardType: TextInputType.url,
                    autocorrect: false,
                    enableSuggestions: false,
                    maxLength: 253,
                    decoration: InputDecoration(
                      labelText: l10n.ticketPrinterHostLabel,
                      counterText: '',
                      errorText: _hostValid
                          ? null
                          : l10n.ticketPrinterHostInvalid,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 28, color: AppColors.line),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.ticketPrinterOnCharge, style: text.titleMedium),
                    const SizedBox(height: 2),
                    Text(l10n.ticketPrinterOnChargeHint, style: muted),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Switch(
                value: _onCharge,
                onChanged: (on) => _touch(() => _onCharge = on),
              ),
            ],
          ),
        ],
        if (failure != null) ...[
          const SizedBox(height: 14),
          NoticeBanner(text: settingsFailureText(l10n, failure)),
        ],
        if (_notPrinted) ...[
          const SizedBox(height: 14),
          NoticeBanner(text: l10n.ticketPrinterSampleError),
        ],
        const SizedBox(height: 18),
        Row(
          children: [
            if (typed != null)
              OutlinedButton(
                // Se prueba lo escrito, esté guardado o no. Desde donde no se llega a la
                // impresora (una tablet, sin su dirección) no hay prueba que hacer.
                onPressed:
                    _printing ||
                        _busy ||
                        !valid ||
                        !ref
                            .read(cashSettingsEditorProvider)
                            .reachesPrinter(typed.host)
                    ? null
                    : () => _printSample(typed),
                child: Text(
                  _printing ? l10n.ticketPrinting : l10n.ticketPrinterSample,
                ),
              ),
            Expanded(
              child: SaveRow(
                saved: _justSaved,
                changed: changed,
                onSave: _busy || !valid || !changed ? null : () => _save(typed),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
