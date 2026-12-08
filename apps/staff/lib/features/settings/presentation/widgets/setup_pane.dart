import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/settings_ports.dart';
import '../../application/setup_editor.dart';
import '../../domain/model/center_setup.dart';
import '../../domain/model/settings_failure.dart';
import 'base_catalog_form.dart';
import 'settings_card.dart';
import 'settings_failure_text.dart';

/// Cómo se llama un paso de la puesta en marcha.
String _setupStepName(AppLocalizations l10n, SetupStep step) => switch (step) {
  SetupStep.businessData => l10n.setupBusinessData,
  SetupStep.centerType => l10n.setupCenterType,
  SetupStep.openingHours => l10n.setupOpeningHours,
  SetupStep.resources => l10n.setupResources,
  SetupStep.catalog => l10n.setupCatalog,
  SetupStep.team => l10n.setupTeam,
  SetupStep.documents => l10n.setupDocuments,
  SetupStep.cash => l10n.setupCash,
  SetupStep.privacyPolicy => l10n.setupPrivacyPolicy,
};

String _stepHint(AppLocalizations l10n, SetupStep step) => switch (step) {
  SetupStep.businessData => l10n.setupBusinessDataHint,
  SetupStep.centerType => l10n.setupCenterTypeHint,
  SetupStep.openingHours => l10n.setupOpeningHoursHint,
  SetupStep.resources => l10n.setupResourcesHint,
  SetupStep.catalog => l10n.setupCatalogHint,
  SetupStep.team => l10n.setupTeamHint,
  SetupStep.documents => l10n.setupDocumentsHint,
  SetupStep.cash => l10n.setupCashHint,
  SetupStep.privacyPolicy => l10n.setupPrivacyPolicyHint,
};

/// El apartado «Puesta en marcha»: qué tiene ya el centro, qué le falta para dar citas y a
/// dónde ir a ponerlo. No configura nada por su cuenta: cada cosa se hace en su apartado.
/// Desde el paso de los servicios se puede partir del catálogo base de la plataforma.
class SetupPane extends ConsumerStatefulWidget {
  const SetupPane({
    required this.open,
    required this.currency,
    required this.onCatalogChanged,
    super.key,
  });

  /// Cómo se va al apartado en el que se hace cada paso. Uno sin apartado no está.
  final Map<SetupStep, VoidCallback> open;
  final String currency;

  /// Se han añadido servicios al catálogo.
  final VoidCallback onCatalogChanged;

  @override
  ConsumerState<SetupPane> createState() => _SetupPaneState();
}

class _SetupPaneState extends ConsumerState<SetupPane> {
  /// Se está eligiendo del catálogo base.
  bool _choosingBase = false;

  /// Los servicios que se acaban de añadir desde el catálogo base.
  int? _added;
  bool _busy = false;
  SettingsFailure? _failure;

  Future<void> _mark(SetupStep step, SetupStatus status) async {
    setState(() {
      _busy = true;
      _failure = null;
      _added = null;
    });
    try {
      await ref.read(setupEditorProvider).mark(step, status);
      await ref.read(setupProgressProvider.future);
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
    final progress = ref.watch(setupProgressProvider);
    final base = ref.watch(baseCatalogProvider);
    final catalog = ref.watch(catalogProvider);
    final failure = _failure;
    final added = _added;
    final hasBase = base.value?.isNotEmpty ?? false;

    if (_choosingBase && base.hasValue && catalog.hasValue) {
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(40, 32, 40, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => setState(() => _choosingBase = false),
                icon: const Icon(Icons.chevron_left),
                label: Text(l10n.settingsSetup),
              ),
            ),
            const SizedBox(height: 8),
            Text(l10n.baseCatalogTitle, style: text.headlineMedium),
            const SizedBox(height: 18),
            BaseCatalogForm(
              services: base.requireValue,
              catalog: catalog.requireValue,
              currency: widget.currency,
              onAdopted: (created) {
                widget.onCatalogChanged();
                setState(() {
                  _choosingBase = false;
                  _added = created;
                });
              },
            ),
          ],
        ),
      );
    }

    Widget row(SetupStepState state) {
      final done = state.status == SetupStatus.done;
      final skipped = state.status == SetupStatus.skipped;
      final open = widget.open[state.step];
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done
                    ? AppColors.accent
                    : skipped
                    ? AppColors.mist
                    : AppColors.white,
                border: Border.all(
                  color: done ? AppColors.accent : AppColors.mist,
                  width: 1.5,
                ),
              ),
              child: done
                  ? const Icon(Icons.check, size: 16, color: AppColors.white)
                  : skipped
                  ? const Icon(
                      Icons.remove,
                      size: 16,
                      color: AppColors.inkMuted,
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _setupStepName(l10n, state.step),
                    style: text.titleMedium?.copyWith(
                      color: skipped ? AppColors.inkMuted : AppColors.ink,
                    ),
                  ),
                  Text(_stepHint(l10n, state.step), style: muted),
                ],
              ),
            ),
            const SizedBox(width: 12),
            if (done)
              StatusTag(l10n.setupDone, tone: StatusTone.positive)
            else if (skipped)
              StatusTag(l10n.setupSkipped, tone: StatusTone.inactive)
            else
              StatusTag(
                state.minimum ? l10n.setupNeeded : l10n.setupPending,
                tone: StatusTone.attention,
              ),
            // Lo que se puede hacer con el paso, cada opción separada de la de al lado.
            for (final action in [
              if (state.step == SetupStep.catalog && hasBase)
                TextButton(
                  onPressed: _busy
                      ? null
                      : () => setState(() {
                          _choosingBase = true;
                          _added = null;
                        }),
                  child: Text(l10n.setupBaseCatalog),
                ),
              // Lo que no deja rastro se marca a mano, y la marca se puede quitar.
              if (state.manual && !skipped)
                TextButton(
                  onPressed: _busy
                      ? null
                      : () => _mark(
                          state.step,
                          done ? SetupStatus.pending : SetupStatus.done,
                        ),
                  child: Text(done ? l10n.setupUnmark : l10n.setupMarkDone),
                ),
              // Lo opcional se puede decir que no se va a hacer, y cambiar de idea.
              if (state.skippable && !done)
                TextButton(
                  onPressed: _busy
                      ? null
                      : () => _mark(
                          state.step,
                          skipped ? SetupStatus.pending : SetupStatus.skipped,
                        ),
                  child: Text(skipped ? l10n.setupUnskip : l10n.setupSkip),
                ),
              if (open != null)
                TextButton(onPressed: open, child: Text(l10n.setupGo)),
            ])
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 8),
                child: action,
              ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(40, 32, 40, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.settingsSetup, style: text.headlineMedium),
          const SizedBox(height: 18),
          SettingsCard(
            title: l10n.setupCard,
            value: progress,
            onRetry: () => ref.invalidate(setupProgressProvider),
            builder: (progress) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text(
                      l10n.setupPercent(progress.percent),
                      style: text.displaySmall,
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            progress.readyToBook
                                ? l10n.setupReady
                                : l10n.setupNotReady(
                                    progress.missingToBook
                                        .map(
                                          (step) => _setupStepName(
                                            l10n,
                                            step,
                                          ).toLowerCase(),
                                        )
                                        .join(', '),
                                  ),
                            style: text.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: const BorderRadius.all(
                              Radius.circular(999),
                            ),
                            child: LinearProgressIndicator(
                              value: progress.percent / 100,
                              minHeight: 8,
                              backgroundColor: AppColors.stone,
                              color: AppColors.accent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(l10n.setupHint, style: muted),
                if (added != null) ...[
                  const SizedBox(height: 12),
                  NoticeBanner(
                    text: l10n.baseCatalogAdded(added),
                    blocking: false,
                  ),
                ],
                const SizedBox(height: 6),
                for (final state in progress.steps) ...[
                  const Divider(height: 1, color: AppColors.line),
                  row(state),
                ],
                if (failure != null) ...[
                  const SizedBox(height: 8),
                  NoticeBanner(text: settingsFailureText(l10n, failure)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
