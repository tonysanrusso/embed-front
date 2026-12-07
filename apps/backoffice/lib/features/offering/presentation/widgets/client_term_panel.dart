import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';
import 'package:embed_shared/ui/widgets/side_panel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/widgets/panel_text_field.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/client_terms_controller.dart';
import '../../domain/model/client_term.dart';
import '../../domain/model/offering_failure.dart';
import 'offered_list_screen.dart';
import 'offering_failure_text.dart';

/// Un término, para darlo de alta o cambiarlo: su singular, su plural y cómo concuerda.
/// Debajo se ve cómo va a escribir la app con él, que es como se ve un plural mal puesto
/// o un género equivocado antes de que llegue a un centro.
class ClientTermPanel extends ConsumerStatefulWidget {
  const ClientTermPanel({required this.onClose, this.term, super.key});

  /// El que se cambia; `null` para dar de alta uno.
  final ClientTerm? term;

  /// Se cierra: al guardar, o sin haber cambiado nada.
  final VoidCallback onClose;

  @override
  ConsumerState<ClientTermPanel> createState() => _ClientTermPanelState();
}

class _ClientTermPanelState extends ConsumerState<ClientTermPanel> {
  late final _singular = TextEditingController(
    text: widget.term?.data.singular,
  );
  late final _plural = TextEditingController(text: widget.term?.data.plural);

  /// `null` mientras no se ha dicho cómo concuerda uno nuevo.
  late bool? _feminine = widget.term?.data.feminine;
  late bool _active = widget.term?.active ?? true;
  bool _busy = false;
  OfferingFailure? _failure;

  @override
  void dispose() {
    _singular.dispose();
    _plural.dispose();
    super.dispose();
  }

  /// Lo que se va a guardar; `null` mientras falte decir cómo concuerda.
  ClientTermData? get _draft => switch (_feminine) {
    null => null,
    final feminine => ClientTermData(
      singular: _singular.text,
      plural: _plural.text,
      feminine: feminine,
      active: _active,
    ).normalized,
  };

  /// Al escribir cambia lo que se puede guardar y cómo se verá.
  void _typed(String _) => setState(() {});

  Future<void> _save(ClientTermData draft) async {
    final controller = ref.read(clientTermsControllerProvider.notifier);
    final term = widget.term;
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      if (term == null) {
        await controller.create(draft);
      } else {
        await controller.change(term.code, draft);
      }
      if (mounted) {
        widget.onClose();
      }
    } on OfferingFailure catch (failure) {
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
    final failure = _failure;
    final draft = _draft;
    final ready = draft != null && draft.valid;

    Widget agreement(String label, {required bool feminine}) => OptionButton(
      pill: true,
      label: label,
      selected: _feminine == feminine,
      onTap: _busy ? null : () => setState(() => _feminine = feminine),
    );

    return SidePanel(
      onDismiss: _busy ? null : widget.onClose,
      children: [
        Text(
          widget.term == null
              ? l10n.termNew
              : l10n.termRow(
                  widget.term!.data.singular,
                  widget.term!.data.plural,
                ),
          style: text.headlineMedium,
        ),
        const SizedBox(height: 18),
        PanelTextField(
          controller: _singular,
          label: l10n.termSingular,
          onChanged: _typed,
          maxLength: 40,
        ),
        PanelTextField(
          controller: _plural,
          label: l10n.termPlural,
          onChanged: _typed,
          maxLength: 40,
        ),
        const SizedBox(height: 6),
        Text(l10n.termAgreement, style: text.labelSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            agreement(l10n.termFeminine, feminine: true),
            agreement(l10n.termMasculine, feminine: false),
          ],
        ),
        if (ready) ...[
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: AppColors.stone,
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.termPreview, style: text.labelSmall),
                const SizedBox(height: 4),
                Text(
                  [
                    l10n.termThe(draft.feminine ? 'f' : 'm', draft.singular),
                    l10n.termThePlural(
                      draft.feminine ? 'f' : 'm',
                      draft.plural,
                    ),
                    l10n.termA(draft.feminine ? 'f' : 'm', draft.singular),
                    l10n.termNewOne(draft.feminine ? 'f' : 'm', draft.singular),
                    l10n.termNoOne(draft.feminine ? 'f' : 'm', draft.singular),
                  ].join(' · '),
                  style: text.bodyMedium?.copyWith(color: AppColors.ink),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 18),
        OfferedSwitch(
          value: _active,
          onChanged: _busy ? null : (on) => setState(() => _active = on),
        ),
        const SizedBox(height: 18),
        if (failure != null) ...[
          NoticeBanner(
            text: offeringFailureText(
              l10n,
              failure,
              nameTaken: l10n.termTaken,
              fallback: l10n.offeredSaveError,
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
              onPressed: _busy || !ready ? null : () => _save(draft),
              child: Text(l10n.save),
            ),
          ],
        ),
      ],
    );
  }
}
