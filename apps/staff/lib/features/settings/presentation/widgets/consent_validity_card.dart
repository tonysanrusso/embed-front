import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/choice_card.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/documents_editor.dart';
import '../../application/settings_ports.dart';
import '../../domain/model/center_templates.dart';
import '../../domain/model/settings_failure.dart';
import 'settings_card.dart';
import 'settings_failure_text.dart';

/// Cada cuánto se firma un consentimiento: en cada cita o una vez, valiendo unos meses. Lo
/// siguen todos los servicios que piden ese documento, y no es parte de su texto: se
/// cambia sin publicar nada.
class ConsentValidityCard extends ConsumerStatefulWidget {
  const ConsentValidityCard({required this.template, super.key});

  final CenterTemplate template;

  @override
  ConsumerState<ConsentValidityCard> createState() =>
      _ConsentValidityCardState();
}

class _ConsentValidityCardState extends ConsumerState<ConsentValidityCard> {
  /// Se firma una vez y vale un tiempo; si no, en cada cita.
  late bool _lasts = widget.template.consentValidityMonths != null;
  late final _months = TextEditingController(
    text: widget.template.consentValidityMonths?.toString() ?? '',
  );

  bool _busy = false;
  bool _saved = false;
  SettingsFailure? _failure;

  @override
  void dispose() {
    _months.dispose();
    super.dispose();
  }

  /// Los meses escritos, si valen; `null` si no.
  int? get _typedMonths {
    final months = int.tryParse(_months.text);
    return months != null &&
            months >= 1 &&
            months <= CenterTemplate.maxConsentValidityMonths
        ? months
        : null;
  }

  void _choose({required bool lasts}) => setState(() {
    _lasts = lasts;
    _saved = false;
  });

  Future<void> _save(int? months) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      await ref
          .read(documentsEditorProvider)
          .setConsentValidity(widget.template, months);
      await ref.read(centerTemplatesProvider.future);
      _saved = true;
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
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final months = _lasts ? _typedMonths : null;
    final changed = months != widget.template.consentValidityMonths;
    // «Vale un tiempo» sin decir cuánto no se puede guardar.
    final complete = !_lasts || months != null;
    final failure = _failure;
    return SettingsFrame(
      title: l10n.consentValidityCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ChoiceCard(
            title: l10n.consentEveryVisit,
            detail: l10n.consentEveryVisitDetail,
            selected: !_lasts,
            onTap: _busy ? null : () => _choose(lasts: false),
          ),
          const SizedBox(height: 10),
          ChoiceCard(
            title: l10n.consentLasts,
            detail: l10n.consentLastsDetail,
            selected: _lasts,
            onTap: _busy ? null : () => _choose(lasts: true),
          ),
          if (_lasts) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Text(l10n.consentLastsBefore, style: text.bodyLarge),
                const SizedBox(width: 12),
                SizedBox(
                  width: 96,
                  child: TextField(
                    controller: _months,
                    enabled: !_busy,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    maxLength: 2,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (_) => setState(() => _saved = false),
                    decoration: InputDecoration(
                      labelText: l10n.consentMonths,
                      counterText: '',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(l10n.consentLastsAfter, style: text.bodyLarge),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              l10n.consentMonthsRange(CenterTemplate.maxConsentValidityMonths),
              style: muted,
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: Text(l10n.consentValidityHint, style: muted)),
              const SizedBox(width: 12),
              if (_saved && !changed)
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Text(
                    l10n.settingsSaved,
                    style: text.bodyMedium?.copyWith(color: AppColors.success),
                  ),
                ),
              OutlinedButton(
                onPressed: _busy || !changed || !complete
                    ? null
                    : () => _save(months),
                child: Text(l10n.settingsSave),
              ),
            ],
          ),
          if (failure != null) ...[
            const SizedBox(height: 12),
            NoticeBanner(text: settingsFailureText(l10n, failure)),
          ],
        ],
      ),
    );
  }
}
