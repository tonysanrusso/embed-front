import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';

import '../../../../l10n/app_localizations.dart';
import 'document_text.dart';
import '../../application/catalog_editor.dart';
import '../../application/settings_ports.dart';
import '../../domain/model/catalog.dart';
import '../../domain/model/center_templates.dart';
import '../../domain/model/settings_failure.dart';
import 'save_row.dart';
import 'settings_failure_text.dart';

/// Una opción de las que se eligen: lo que se ve y lo que pasa a pedir el servicio.
typedef _Choice = ({String label, bool selected, VoidCallback? onTap});

/// Lo que un servicio pide a la clienta antes de empezar (registro, consentimiento,
/// cuestionario, fotos) y lo que se apunta al terminar. Solo ofrece los documentos
/// publicados y en uso; un centro sin ficha clínica solo ve el registro.
class CatalogRequirementsForm extends ConsumerStatefulWidget {
  const CatalogRequirementsForm({
    required this.sheet,
    required this.clinicalRecord,
    required this.clinicalPhotos,
    required this.onChanged,
    super.key,
  });

  final ServiceSheet sheet;
  final bool clinicalRecord;
  final bool clinicalPhotos;

  /// Ha cambiado lo que pide el servicio.
  final VoidCallback onChanged;

  @override
  ConsumerState<CatalogRequirementsForm> createState() =>
      _CatalogRequirementsFormState();
}

class _CatalogRequirementsFormState
    extends ConsumerState<CatalogRequirementsForm> {
  /// Lo que hay guardado: con ello se sabe si algo ha cambiado.
  late ServiceRequirements _saved = widget.sheet.requirements;
  late ServiceRequirements _typed = _saved;
  bool _busy = false;
  bool _justSaved = false;
  SettingsFailure? _failure;

  void _set(ServiceRequirements requirements) => setState(() {
    _typed = requirements;
    _failure = null;
    _justSaved = false;
  });

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      final saved = await ref
          .read(catalogEditorProvider)
          .saveRequirements(widget.sheet.id, _typed.settled);
      _saved = saved.requirements;
      _typed = _saved;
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
    final failure = _failure;
    final typed = _typed;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);

    // Los consentimientos los pide cualquier centro; las notas, solo con ficha clínica.
    final loadedTemplates = ref.watch(centerTemplatesProvider);
    final loadedNotes = widget.clinicalRecord
        ? ref.watch(noteTemplatesProvider)
        : null;
    final templates = loadedTemplates.value;
    final notes = loadedNotes != null && loadedNotes.hasValue
        ? loadedNotes.requireValue
        : null;

    /// Los que se pueden pedir de una clase y, si el servicio tiene uno que ya no se
    /// puede, ese también, para que se vea y se pueda cambiar.
    List<({String id, String name})> usable(
      TemplateKind kind,
      String? chosen,
    ) => [
      for (final template in templates?.of(kind) ?? const <CenterTemplate>[])
        if ((template.active && template.current != null) ||
            template.id == chosen)
          (id: template.id, name: template.name),
    ];

    Widget block(
      String title,
      String hint,
      List<_Choice> choices, {
      String? note,
    }) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(height: 1, color: AppColors.line),
        const SizedBox(height: 12),
        Text(title, style: text.titleMedium),
        const SizedBox(height: 2),
        Text(hint, style: muted),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final choice in choices)
              OptionButton(
                label: choice.label,
                selected: choice.selected,
                pill: true,
                onTap: _busy ? null : choice.onTap,
              ),
          ],
        ),
        if (note != null) ...[
          const SizedBox(height: 8),
          Text(
            note,
            style: text.bodyMedium?.copyWith(color: AppColors.warning),
          ),
        ],
        const SizedBox(height: 12),
      ],
    );

    final consents = usable(TemplateKind.consent, typed.consentId);
    final questions = usable(
      TemplateKind.treatmentQuestions,
      typed.questionsId,
    );
    final hasHealth =
        templates == null ||
        templates
            .of(TemplateKind.healthQuestionnaire)
            .any((template) => template.active && template.current != null);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.catalogRequiresHint, style: muted),
        const SizedBox(height: 10),
        block(
          l10n.catalogRequiresRegistration,
          l10n.catalogRequiresRegistrationHint,
          [
            for (final level in RegistrationLevel.values)
              (
                label: switch (level) {
                  RegistrationLevel.walkIn => l10n.catalogRegistrationNone,
                  RegistrationLevel.basic => l10n.catalogRegistrationBasic,
                  RegistrationLevel.full => l10n.catalogRegistrationFull,
                },
                selected: typed.effectiveRegistration == level,
                // Con consentimiento no se elige: tiene que ser completo.
                onTap: typed.registrationForced
                    ? null
                    : () => _set(typed.withRegistration(level)),
              ),
          ],
          note: typed.registrationForced
              ? l10n.catalogRegistrationForced
              : null,
        ),
        block(
          l10n.templateConsent,
          l10n.catalogRequiresConsentHint,
          [
            (
              label: l10n.catalogConsentNone,
              selected: typed.consentId == null,
              onTap: () => _set(typed.withConsent(null)),
            ),
            for (final consent in consents)
              (
                label: consent.name,
                selected: typed.consentId == consent.id,
                onTap: () => _set(typed.withConsent(consent.id)),
              ),
          ],
          note: templates != null && consents.isEmpty
              ? l10n.catalogRequiresNoConsents
              : null,
        ),
        // Cada cuánto se firma lo dice el documento elegido: aquí solo se recuerda.
        if (switch (typed.consentId) {
              null => null,
              final id => templates?.byId(id),
            }
            case final chosen?)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              l10n.catalogConsentValidity(consentValidityText(l10n, chosen)),
              style: muted,
            ),
          ),
        if (widget.clinicalRecord) ...[
          block(
            l10n.templateHealthQuestionnaire,
            l10n.catalogRequiresHealthHint,
            [
              (
                label: l10n.catalogHealthNone,
                selected: !typed.asksHealth,
                onTap: () => _set(typed.withHealth(asked: false)),
              ),
              (
                label: l10n.catalogHealthOnly,
                selected: typed.asksHealth && typed.questionsId == null,
                onTap: () => _set(typed.withHealth(asked: true)),
              ),
              for (final own in questions)
                (
                  label: l10n.catalogHealthWith(own.name),
                  selected: typed.questionsId == own.id,
                  onTap: () =>
                      _set(typed.withHealth(asked: true, questionsId: own.id)),
                ),
            ],
            note: typed.asksHealth && !hasHealth
                ? l10n.catalogRequiresNoHealth
                : null,
          ),
        ],
        if (widget.clinicalPhotos)
          block(l10n.catalogRequiresPhotos, l10n.catalogRequiresPhotosHint, [
            for (final policy in PhotosPolicy.values)
              (
                label: switch (policy) {
                  PhotosPolicy.none => l10n.catalogPhotosNone,
                  PhotosPolicy.recommended => l10n.catalogPhotosRecommended,
                  PhotosPolicy.required => l10n.catalogPhotosRequired,
                },
                selected: typed.photos == policy,
                onTap: () => _set(typed.withPhotos(policy)),
              ),
          ]),
        if (widget.clinicalRecord)
          block(l10n.skipStepSessionNotes, l10n.catalogRequiresNotesHint, [
            (
              label: l10n.catalogNotesFree,
              selected: typed.notesId == null,
              onTap: () => _set(typed.withNotes(null)),
            ),
            for (final template in notes ?? const [])
              if (template.active || template.id == typed.notesId)
                (
                  label: template.data.name,
                  selected: typed.notesId == template.id,
                  onTap: () => _set(typed.withNotes(template.id)),
                ),
          ]),
        if (failure != null) ...[
          NoticeBanner(text: settingsFailureText(l10n, failure)),
          const SizedBox(height: 12),
        ],
        SaveRow(
          saved: _justSaved,
          changed: typed.settled != _saved.settled,
          onSave: _busy || typed.settled == _saved.settled ? null : _save,
        ),
      ],
    );
  }
}
