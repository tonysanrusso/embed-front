import 'package:embed_shared/ui/widgets/nudge.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/amount_text.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../core/ui/money_text.dart';

import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/catalog_editor.dart';
import '../../domain/model/catalog.dart';
import '../../domain/model/settings_failure.dart';
import 'save_row.dart';
import 'settings_failure_text.dart';

/// El adelanto que se pide al reservar un servicio: ninguno, un importe o un porcentaje
/// de su precio.
class CatalogDepositForm extends ConsumerStatefulWidget {
  const CatalogDepositForm({
    required this.sheet,
    required this.currency,
    required this.onChanged,
    super.key,
  });

  final ServiceSheet sheet;
  final String currency;

  /// Ha cambiado el adelanto del servicio.
  final VoidCallback onChanged;

  @override
  ConsumerState<CatalogDepositForm> createState() => _CatalogDepositFormState();
}

class _CatalogDepositFormState extends ConsumerState<CatalogDepositForm> {
  /// Lo que hay guardado: con ello se sabe si algo ha cambiado.
  late ServiceDeposit _saved = widget.sheet.deposit;
  late DepositKind _kind = _saved.kind;
  late final _value = TextEditingController(
    text: switch (_saved.value) {
      final value? => numberText(value),
      null => '',
    },
  );
  bool _busy = false;
  bool _justSaved = false;
  SettingsFailure? _failure;

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  /// Lo elegido, tal como se guardaría.
  ServiceDeposit get _typed => _kind == DepositKind.none
      ? ServiceDeposit.none
      : ServiceDeposit(kind: _kind, value: parseAmount(_value.text));

  void _touch(VoidCallback change) => setState(() {
    change();
    _failure = null;
    _justSaved = false;
  });

  Future<void> _save(ServiceDeposit deposit) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      final saved = await ref
          .read(catalogEditorProvider)
          .saveDeposit(widget.sheet.id, deposit);
      _saved = saved.deposit;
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
    final typed = _typed;
    final failure = _failure;
    final written = _value.text.trim().isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.catalogDepositHint,
          style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OptionButton(
              label: l10n.catalogDepositNone,
              selected: _kind == DepositKind.none,
              pill: true,
              onTap: () => _touch(() => _kind = DepositKind.none),
            ),
            OptionButton(
              label: l10n.catalogDepositFixed,
              selected: _kind == DepositKind.fixed,
              pill: true,
              onTap: () => _touch(() => _kind = DepositKind.fixed),
            ),
            OptionButton(
              label: l10n.catalogDepositPercent,
              selected: _kind == DepositKind.percent,
              pill: true,
              onTap: () => _touch(() => _kind = DepositKind.percent),
            ),
          ],
        ),
        if (_kind != DepositKind.none) ...[
          const SizedBox(height: 14),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: SizedBox(
              width: 260,
              child: FieldNudge(
                child: TextField(
                  controller: _value,
                  onChanged: (_) => _touch(() {}),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: _kind == DepositKind.fixed
                        ? l10n.catalogDepositAmount(
                            currencySymbol(widget.currency),
                          )
                        : l10n.catalogDepositShare,
                    errorText: written && !typed.valid
                        ? _kind == DepositKind.fixed
                              ? l10n.catalogDepositAmountInvalid
                              : l10n.catalogDepositShareInvalid
                        : null,
                  ),
                ),
              ),
            ),
          ),
        ],
        if (failure != null) ...[
          const SizedBox(height: 14),
          NoticeBanner(text: settingsFailureText(l10n, failure)),
        ],
        const SizedBox(height: 14),
        SaveRow(
          saved: _justSaved,
          changed: typed != _saved,
          onSave: _busy || !typed.valid || typed == _saved
              ? null
              : () => _save(typed),
        ),
      ],
    );
  }
}
