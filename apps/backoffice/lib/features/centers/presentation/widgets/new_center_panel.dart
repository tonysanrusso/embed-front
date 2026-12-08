import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/pickers/date_picker.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';
import 'package:embed_shared/ui/widgets/side_panel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/today.dart';
import '../../../../core/ui/widgets/load_error_row.dart';
import '../../../../core/ui/widgets/panel_text_field.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/centers_list_controller.dart';
import '../../application/centers_ports.dart';
import '../../domain/model/centers_failure.dart';
import '../../domain/model/new_center.dart';
import 'centers_failure_text.dart';

/// El alta de un centro, a un lado de la lista: lo mínimo para que exista y para que
/// quien lo lleva pueda entrar. Lo demás lo completa el centro en su puesta en marcha.
class NewCenterPanel extends ConsumerStatefulWidget {
  const NewCenterPanel({
    required this.onClose,
    required this.onCreated,
    super.key,
  });

  final VoidCallback onClose;

  /// Se ha dado de alta: lleva el correo al que llega la invitación.
  final ValueChanged<String> onCreated;

  @override
  ConsumerState<NewCenterPanel> createState() => _NewCenterPanelState();
}

class _NewCenterPanelState extends ConsumerState<NewCenterPanel> {
  final _tradeName = TextEditingController();
  final _ownerName = TextEditingController();
  final _ownerEmail = TextEditingController();
  final _ownerPhone = TextEditingController();
  final _notes = TextEditingController();
  String? _countryCode;
  DateTime? _trialEndsOn;
  bool _busy = false;
  CentersFailure? _failure;

  @override
  void dispose() {
    _tradeName.dispose();
    _ownerName.dispose();
    _ownerEmail.dispose();
    _ownerPhone.dispose();
    _notes.dispose();
    super.dispose();
  }

  /// Lo escrito, para ese país.
  NewCenter _draftIn(String? countryCode) => NewCenter(
    tradeName: _tradeName.text,
    countryCode: countryCode,
    ownerName: _ownerName.text,
    ownerEmail: _ownerEmail.text,
    ownerPhone: _ownerPhone.text,
    trialEndsOn: _trialEndsOn,
    notes: _notes.text,
  );

  /// Al escribir cambia si se puede dar de alta.
  void _typed(String _) => setState(() {});

  Future<void> _pickTrialEnd() async {
    final today = ref.read(todayProvider);
    final picked = await ref.read(datePickerProvider)(
      context,
      title: AppLocalizations.of(context).centerTrialEnds,
      initial: _trialEndsOn ?? today,
      first: today,
    );
    if (picked != null && mounted) {
      setState(() => _trialEndsOn = picked);
    }
  }

  Future<void> _create(NewCenter draft) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      await ref.read(centersListControllerProvider.notifier).create(draft);
      if (mounted) {
        widget.onCreated(draft.ownerEmail.trim());
      }
    } on CentersFailure catch (failure) {
      if (mounted) {
        setState(() {
          _busy = false;
          _failure = failure;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final countries = ref.watch(countriesProvider);
    final loaded = countries.value;
    // Con un solo país no hay nada que elegir: ya está elegido.
    final countryCode =
        _countryCode ?? (loaded?.length == 1 ? loaded!.single.code : null);
    final draft = _draftIn(countryCode);
    final failure = _failure;

    return SidePanel(
      onDismiss: _busy ? null : widget.onClose,
      children: [
        Text(l10n.centerNew, style: text.headlineMedium),
        const SizedBox(height: 6),
        Text(l10n.centerNewAbout, style: muted),
        const SizedBox(height: 18),
        PanelTextField(
          controller: _tradeName,
          label: l10n.centerTradeName,
          onChanged: _typed,
        ),
        Text(l10n.centerCountry, style: text.labelSmall),
        const SizedBox(height: 8),
        if (countries.hasError && loaded == null)
          LoadErrorRow(
            text: l10n.centerCountriesError,
            onRetry: () => ref.invalidate(countriesProvider),
          )
        else if (loaded == null)
          const Align(
            alignment: AlignmentDirectional.centerStart,
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final country in loaded)
                OptionButton(
                  pill: true,
                  label: l10n.centerCountryOption(
                    country.name,
                    country.currency,
                  ),
                  selected: countryCode == country.code,
                  onTap: _busy
                      ? null
                      : () => setState(() => _countryCode = country.code),
                ),
            ],
          ),
        const SizedBox(height: 18),
        Text(l10n.centerOwner, style: text.labelSmall),
        // Aire para el rótulo del primer campo, que sube al rellenarlo.
        const SizedBox(height: 14),
        PanelTextField(
          controller: _ownerName,
          label: l10n.centerOwnerName,
          onChanged: _typed,
        ),
        PanelTextField(
          controller: _ownerEmail,
          label: l10n.centerOwnerEmail,
          onChanged: _typed,
          keyboard: TextInputType.emailAddress,
          maxLength: 254,
        ),
        PanelTextField(
          controller: _ownerPhone,
          label: l10n.centerOwnerPhone,
          onChanged: _typed,
          keyboard: TextInputType.phone,
          maxLength: 30,
        ),
        Text(l10n.centerOwnerHint, style: muted),
        const SizedBox(height: 18),
        Text(l10n.centerTrial, style: text.labelSmall),
        const SizedBox(height: 4),
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: Text(switch (_trialEndsOn) {
                null => l10n.centerTrialDefault,
                final day => l10n.centerTrialUntil(
                  DateFormat.yMMMMd(locale).format(day),
                ),
              }, style: text.bodyLarge),
            ),
            if (_trialEndsOn != null)
              TextButton(
                onPressed: _busy
                    ? null
                    : () => setState(() => _trialEndsOn = null),
                child: Text(l10n.dateClear),
              ),
            TextButton(
              onPressed: _busy ? null : _pickTrialEnd,
              child: Text(l10n.datePick),
            ),
          ],
        ),
        const SizedBox(height: 12),
        PanelTextField(
          controller: _notes,
          label: l10n.centerNotes,
          onChanged: _typed,
          maxLength: 4000,
          lines: 3,
        ),
        if (failure != null) ...[
          NoticeBanner(
            text: centersFailureText(
              l10n,
              failure,
              fallback: l10n.centerCreateError,
            ),
          ),
          const SizedBox(height: 12),
        ],
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(
              onPressed: _busy ? null : widget.onClose,
              child: Text(l10n.cancel),
            ),
            const SizedBox(width: 10),
            FilledButton(
              onPressed: _busy || !draft.valid ? null : () => _create(draft),
              child: Text(l10n.centerCreate),
            ),
          ],
        ),
      ],
    );
  }
}
