import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/settings_ports.dart';
import '../../application/skip_reasons_editor.dart';
import '../../domain/model/skip_reasons.dart';
import 'named_list_form.dart';
import 'settings_card.dart';

/// Los motivos que se eligen con un toque cuando en una cita no se hace un paso. Primero
/// los que valen para cualquier paso, con los habituales a mano; los de un paso concreto,
/// plegados debajo.
class SkipReasonsCard extends ConsumerStatefulWidget {
  const SkipReasonsCard({
    required this.clinicalRecord,
    required this.clinicalPhotos,
    super.key,
  });

  /// Sin ficha clínica no hay cuestionario ni notas que saltarse.
  final bool clinicalRecord;

  /// Sin fotos clínicas no hay fotos, ni su autorización, que saltarse.
  final bool clinicalPhotos;

  @override
  ConsumerState<SkipReasonsCard> createState() => _SkipReasonsCardState();
}

class _SkipReasonsCardState extends ConsumerState<SkipReasonsCard> {
  /// El paso concreto cuyos motivos se están viendo. Sin elegir, el primero que tiene.
  SkipStep? _step;

  /// Los motivos de un paso concreto, a la vista. Sin decidir, se ven si hay alguno.
  bool? _byStepOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final editor = ref.read(skipReasonsEditorProvider);
    final steps = [
      for (final step in SkipStep.values)
        if (step != SkipStep.any &&
            step.offered(
              clinicalRecord: widget.clinicalRecord,
              clinicalPhotos: widget.clinicalPhotos,
            ))
          step,
    ];

    String name(SkipStep step) => switch (step) {
      SkipStep.any => l10n.skipStepAny,
      SkipStep.registration => l10n.skipStepRegistration,
      SkipStep.privacyPolicy => l10n.templatePrivacyPolicy,
      SkipStep.photoAuthorization => l10n.templatePhotoAuthorization,
      SkipStep.healthQuestionnaire => l10n.templateHealthQuestionnaire,
      SkipStep.photosBefore => l10n.skipStepPhotosBefore,
      SkipStep.sessionNotes => l10n.skipStepSessionNotes,
      SkipStep.photosAfter => l10n.skipStepPhotosAfter,
    };

    return SettingsCard(
      title: l10n.skipReasonsCard,
      value: ref.watch(centerSkipReasonsProvider),
      onRetry: () => ref.invalidate(centerSkipReasonsProvider),
      builder: (reasons) {
        List<SkipReasonEntry> of(SkipStep step) => [
          for (final reason in reasons)
            if (reason.step == step) reason,
        ];
        List<NamedEntry> entries(SkipStep step) => [
          for (final reason in of(step))
            NamedEntry(id: reason.id, name: reason.description),
        ];
        final withOwn = steps.where((step) => of(step).isNotEmpty);
        final step = _step ?? withOwn.firstOrNull ?? steps.first;
        final open = _byStepOpen ?? withOwn.isNotEmpty;
        final ownCount = withOwn.fold(0, (sum, step) => sum + of(step).length);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.skipReasonsHint, style: muted),
            const SizedBox(height: 22),
            Text(name(SkipStep.any), style: text.titleMedium),
            const SizedBox(height: 4),
            NamedListForm(
              key: const ValueKey(SkipStep.any),
              hint: l10n.skipReasonsAnyHint,
              newLabel: l10n.skipReasonNew,
              maxLength: 200,
              entries: entries(SkipStep.any),
              suggestionsLabel: l10n.skipReasonsSuggested,
              suggestions: [
                l10n.skipSuggestDeclined,
                l10n.skipSuggestNoTime,
                l10n.skipSuggestOnPaper,
                l10n.skipSuggestNotNeeded,
              ],
              onAdd: (description) => editor.add(SkipStep.any, description),
              onRename: editor.rename,
              onRemove: editor.remove,
            ),
            const SizedBox(height: 22),
            const Divider(height: 1, color: AppColors.line),
            Semantics(
              button: true,
              expanded: open,
              child: InkWell(
                onTap: () => setState(() => _byStepOpen = !open),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.skipReasonsByStep,
                              style: text.titleMedium,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              ownCount == 0
                                  ? l10n.skipReasonsByStepHint
                                  : l10n.skipReasonsByStepCount(ownCount),
                              style: muted,
                            ),
                          ],
                        ),
                      ),
                      AnimatedRotation(
                        turns: open ? 0.5 : 0,
                        duration: const Duration(milliseconds: 200),
                        child: const Icon(
                          Icons.expand_more,
                          color: AppColors.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (open) ...[
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final each in steps)
                    OptionButton(
                      label: of(each).isEmpty
                          ? name(each)
                          : l10n.skipStepCount(name(each), of(each).length),
                      selected: each == step,
                      pill: true,
                      onTap: () => setState(() => _step = each),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              NamedListForm(
                // Cada paso, su lista: lo que se estuviera escribiendo no pasa a otro.
                key: ValueKey(step),
                hint: l10n.skipReasonsStepHint(name(step)),
                newLabel: l10n.skipReasonNew,
                maxLength: 200,
                entries: entries(step),
                onAdd: (description) => editor.add(step, description),
                onRename: editor.rename,
                onRemove: editor.remove,
              ),
            ],
          ],
        );
      },
    );
  }
}
