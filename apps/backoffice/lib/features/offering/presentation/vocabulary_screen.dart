import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../application/client_terms_controller.dart';
import '../domain/model/offering_failure.dart';
import 'widgets/client_term_panel.dart';
import 'widgets/offered_list_screen.dart';
import 'widgets/offering_failure_text.dart';

/// El vocabulario: las palabras con las que un centro puede llamar a quien atiende. La
/// app del centro escribe con la que elija.
class VocabularyScreen extends ConsumerStatefulWidget {
  const VocabularyScreen({super.key});

  @override
  ConsumerState<VocabularyScreen> createState() => _VocabularyScreenState();
}

class _VocabularyScreenState extends ConsumerState<VocabularyScreen> {
  /// El término que se está cambiando, por su código.
  String? _editing;
  bool _creating = false;
  bool _moving = false;
  String? _error;

  Future<void> _move(String code, {required bool up}) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _moving = true;
      _error = null;
    });
    String? error;
    try {
      await ref.read(clientTermsControllerProvider.notifier).move(code, up: up);
    } on OfferingFailure catch (failure) {
      error = offeringFailureText(
        l10n,
        failure,
        nameTaken: l10n.termTaken,
        fallback: l10n.offeredMoveError,
      );
    }
    if (mounted) {
      setState(() {
        _moving = false;
        _error = error;
      });
    }
  }

  void _close() => setState(() {
    _editing = null;
    _creating = false;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final terms = ref.watch(clientTermsControllerProvider);
    final loaded = terms.value;
    final editing = loaded?.where((term) => term.code == _editing).firstOrNull;

    return OfferedListScreen(
      title: l10n.sectionVocabulary,
      about: l10n.vocabularyAbout,
      newLabel: l10n.termNew,
      emptyText: l10n.termsNone,
      rows: loaded == null
          ? null
          : [
              for (final term in loaded)
                OfferedRow(
                  code: term.code,
                  title: l10n.termRow(term.data.singular, term.data.plural),
                  // Cómo concuerda, que es lo que no se ve en la palabra sola.
                  about: l10n.termThe(
                    term.data.feminine ? 'f' : 'm',
                    term.data.singular,
                  ),
                  active: term.active,
                ),
            ],
      failed: terms.hasError,
      busy: _moving,
      error: _error,
      onRetry: () => ref.invalidate(clientTermsControllerProvider),
      onNew: () => setState(() {
        _creating = true;
        _error = null;
      }),
      onOpen: (code) => setState(() {
        _editing = code;
        _error = null;
      }),
      onMove: _move,
      panel: _creating
          ? ClientTermPanel(onClose: _close)
          : editing != null
          ? ClientTermPanel(
              key: ValueKey(editing.code),
              term: editing,
              onClose: _close,
            )
          : null,
    );
  }
}
