import 'package:embed_shared/ui/widgets/nudge.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../core/ui/client_words.dart';

import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/business_editor.dart';
import '../../application/settings_ports.dart';
import '../../domain/model/branch_contact.dart';
import '../../domain/model/business_data.dart';
import '../../domain/model/settings_failure.dart';
import 'save_row.dart';
import 'business_logo_card.dart';
import 'settings_card.dart';
import 'settings_failure_text.dart';

/// El apartado «Datos del negocio»: cómo se llama, con qué documento tributa, en qué
/// régimen y a qué se dedica.
class BusinessPane extends ConsumerWidget {
  const BusinessPane({required this.onSaved, super.key});

  /// Se han guardado: el nombre del centro, que se enseña en más sitios, puede ser otro.
  final VoidCallback onSaved;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(40, 32, 40, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.settingsBusiness,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 18),
          SettingsCard(
            title: l10n.businessCard,
            value: ref.watch(businessSheetProvider),
            onRetry: () => ref.invalidate(businessSheetProvider),
            builder: (sheet) => _BusinessForm(sheet: sheet, onSaved: onSaved),
          ),
          const SizedBox(height: 14),
          SettingsCard(
            title: l10n.businessContactCard,
            value: ref.watch(branchContactProvider),
            onRetry: () => ref.invalidate(branchContactProvider),
            builder: (contact) => _ContactForm(contact: contact),
          ),
          const SizedBox(height: 14),
          const BusinessLogoCard(),
        ],
      ),
    );
  }
}

class _BusinessForm extends ConsumerStatefulWidget {
  const _BusinessForm({required this.sheet, required this.onSaved});

  final BusinessSheet sheet;
  final VoidCallback onSaved;

  @override
  ConsumerState<_BusinessForm> createState() => _BusinessFormState();
}

class _BusinessFormState extends ConsumerState<_BusinessForm> {
  /// Lo que hay guardado: con ello se sabe si algo ha cambiado.
  late BusinessData _saved = widget.sheet.data;
  late final _tradeName = TextEditingController(text: _saved.tradeName);
  late final _legalName = TextEditingController(text: _saved.legalName ?? '');
  late final _taxId = TextEditingController(text: _saved.taxId ?? '');
  late String? _regime = _saved.taxRegimeCode;
  late final _types = {..._saved.centerTypes};
  late String _term = _saved.clientTerm;
  bool _busy = false;
  bool _justSaved = false;
  SettingsFailure? _failure;

  @override
  void dispose() {
    _tradeName.dispose();
    _legalName.dispose();
    _taxId.dispose();
    super.dispose();
  }

  static String? _orNull(String text) =>
      text.trim().isEmpty ? null : text.trim();

  /// Lo escrito, tal como se guardaría.
  BusinessData get _typed => BusinessData(
    tradeName: _tradeName.text.trim(),
    legalName: _orNull(_legalName.text),
    taxId: _orNull(_taxId.text),
    taxRegimeCode: _regime,
    centerTypes: {..._types},
    clientTerm: _term,
  );

  void _touch(VoidCallback change) => setState(() {
    change();
    _failure = null;
    _justSaved = false;
  });

  Future<void> _save(BusinessData data) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      _saved = await ref.read(businessEditorProvider).save(data);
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
    final sheet = widget.sheet;
    final typed = _typed;
    final failure = _failure;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldNudge(
          child: TextField(
            controller: _tradeName,
            onChanged: (_) => _touch(() {}),
            maxLength: 200,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: l10n.businessTradeName,
              counterText: '',
              errorText: typed.valid ? null : l10n.businessTradeNameRequired,
            ),
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _legalName,
          onChanged: (_) => _touch(() {}),
          maxLength: 200,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            labelText: l10n.businessLegalName,
            counterText: '',
          ),
        ),
        const SizedBox(height: 14),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: SizedBox(
            width: 320,
            child: TextField(
              controller: _taxId,
              onChanged: (_) => _touch(() {}),
              maxLength: 20,
              keyboardType: sheet.taxIdDigitsOnly
                  ? TextInputType.number
                  : TextInputType.text,
              decoration: InputDecoration(
                labelText: sheet.taxIdName ?? l10n.businessTaxIdGeneric,
                counterText: '',
              ),
            ),
          ),
        ),
        const Divider(height: 28, color: AppColors.line),
        Text(l10n.businessRegime, style: text.titleMedium),
        const SizedBox(height: 2),
        Text(
          l10n.businessRegimeHint,
          style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final regime in sheet.taxRegimes)
              OptionButton(
                label: regime.name,
                selected: _regime == regime.code,
                pill: true,
                onTap: () => _touch(() => _regime = regime.code),
              ),
          ],
        ),
        const Divider(height: 28, color: AppColors.line),
        Text(l10n.businessType, style: text.titleMedium),
        const SizedBox(height: 2),
        Text(
          l10n.businessTypeHint,
          style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final type in sheet.centerTypes)
              OptionButton(
                label: type.name,
                selected: _types.contains(type.code),
                pill: true,
                // Se marcan y se desmarcan: un centro puede dedicarse a varias cosas.
                onTap: () => _touch(() {
                  if (!_types.remove(type.code)) {
                    _types.add(type.code);
                  }
                }),
              ),
          ],
        ),
        const Divider(height: 28, color: AppColors.line),
        Text(l10n.businessTerm, style: text.titleMedium),
        const SizedBox(height: 2),
        Text(
          l10n.businessTermHint,
          style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final term in sheet.clientTerms)
              OptionButton(
                label: ClientWords.sentence(term.plural),
                selected: _term == term.code,
                pill: true,
                onTap: () => _touch(() => _term = term.code),
              ),
          ],
        ),
        if (failure != null) ...[
          const SizedBox(height: 14),
          NoticeBanner(
            text: settingsFailureText(
              l10n,
              failure,
              taxIdName: sheet.taxIdName,
            ),
          ),
        ],
        const SizedBox(height: 18),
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

/// Dónde está el centro y cómo se le llama o se le escribe. Se guarda aparte de los datos
/// del negocio: son de la sede.
class _ContactForm extends ConsumerStatefulWidget {
  const _ContactForm({required this.contact});

  final BranchContact contact;

  @override
  ConsumerState<_ContactForm> createState() => _ContactFormState();
}

class _ContactFormState extends ConsumerState<_ContactForm> {
  /// Lo que hay guardado: con ello se sabe si algo ha cambiado.
  late BranchContact _saved = widget.contact;
  late final _address = TextEditingController(text: _saved.address ?? '');
  late final _phone = TextEditingController(text: _saved.phone ?? '');
  late final _whatsapp = TextEditingController(text: _saved.whatsapp ?? '');
  bool _busy = false;
  bool _justSaved = false;
  SettingsFailure? _failure;

  @override
  void dispose() {
    _address.dispose();
    _phone.dispose();
    _whatsapp.dispose();
    super.dispose();
  }

  void _touch() => setState(() {
    _failure = null;
    _justSaved = false;
  });

  Future<void> _save(BranchContact contact) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      _saved = await ref.read(businessEditorProvider).saveContact(contact);
      // El WhatsApp se guarda sin espacios: se enseña como ha quedado.
      _whatsapp.text = _saved.whatsapp ?? '';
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
    final typed = BranchContact.typed(
      address: _address.text,
      phone: _phone.text,
      whatsapp: _whatsapp.text,
    );
    final failure = _failure;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _address,
          onChanged: (_) => _touch(),
          maxLength: 300,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: l10n.businessAddress,
            helperText: l10n.businessAddressHint,
            counterText: '',
          ),
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                controller: _phone,
                onChanged: (_) => _touch(),
                maxLength: 30,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: l10n.businessPhone,
                  counterText: '',
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FieldNudge(
                child: TextField(
                  controller: _whatsapp,
                  onChanged: (_) => _touch(),
                  maxLength: 30,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: l10n.businessWhatsapp,
                    helperText: l10n.businessWhatsappHint,
                    errorText: typed.whatsappValid
                        ? null
                        : l10n.businessWhatsappInvalid,
                    counterText: '',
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
          onSave: _busy || !typed.whatsappValid || typed == _saved
              ? null
              : () => _save(typed),
        ),
      ],
    );
  }
}
