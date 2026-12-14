import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';

import '../../../../core/ui/unsaved_changes.dart';
import '../../../../core/ui/widgets/folded_section.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/documents_editor.dart';
import '../../application/settings_ports.dart';
import '../../domain/model/center_templates.dart';
import '../../domain/model/settings_failure.dart';
import 'document_form.dart';
import 'document_text.dart';
import 'settings_card.dart';
import 'session_note_form.dart';
import 'settings_failure_text.dart';

/// El apartado «Documentos»: lo que la clienta acepta, firma o responde, ordenado por
/// para qué sirve; de cada uno se abre su ficha, y al añadir se parte de la biblioteca de
/// la plataforma o de cero. Al final, lo que la profesional apunta de cada sesión.
///
/// En cada lista va primero lo que se usa; lo que ya no, plegado al final: se conserva por
/// lo que se firmó con ello, pero no estorba.
class DocumentsPane extends ConsumerStatefulWidget {
  const DocumentsPane({
    required this.clinicalRecord,
    required this.clinicalPhotos,
    super.key,
  });

  /// Sin ficha clínica el centro no tiene cuestionarios ni notas de sesión.
  final bool clinicalRecord;

  /// Sin fotos clínicas no hay nada que autorizar sobre ellas.
  final bool clinicalPhotos;

  @override
  ConsumerState<DocumentsPane> createState() => _DocumentsPaneState();
}

class _DocumentsPaneState extends ConsumerState<DocumentsPane> {
  /// La clase del documento cuya ficha está abierta.
  TemplateKind? _formKind;

  /// El que está abierto; `null` si es uno en blanco que aún no se ha guardado.
  String? _openId;

  /// Está abierta la ficha de una plantilla de notas: esa, o una nueva sin guardar.
  bool _noteOpen = false;
  String? _noteId;

  /// Se está eligiendo de qué partir para añadir uno de esta clase.
  TemplateKind? _choosing;

  /// Cambia con cada ficha que se abre, para que no herede lo escrito en la anterior.
  int _opened = 0;
  bool _busy = false;
  SettingsFailure? _failure;

  void _open(TemplateKind kind, {String? id}) => setState(() {
    _formKind = kind;
    _openId = id;
    _choosing = null;
    _failure = null;
    _opened++;
  });

  void _openNote({String? id}) => setState(() {
    _noteOpen = true;
    _noteId = id;
    _opened++;
  });

  /// Vuelve a la lista. Si lo abierto tiene cambios sin guardar, pregunta antes.
  Future<void> _leave() async {
    if (await UnsavedChangesScope.confirmLeave(context) && mounted) {
      _backToList();
    }
  }

  void _backToList() => setState(() {
    _noteOpen = false;
    _noteId = null;
    _formKind = null;
    _openId = null;
    _choosing = null;
    _failure = null;
  });

  /// Añadir uno: si la biblioteca tiene de qué partir se elige; si no, en blanco.
  void _add(CenterTemplates templates, TemplateKind kind) {
    if (templates.startingPoints(kind).isEmpty) {
      _open(kind);
    } else {
      setState(() {
        _choosing = kind;
        _failure = null;
      });
    }
  }

  Future<void> _copy(LibraryText text) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      final id = await ref.read(documentsEditorProvider).copy(text.id);
      await ref.read(centerTemplatesProvider.future);
      if (mounted) {
        _open(text.kind, id: id);
      }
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
    final locale = Localizations.localeOf(context).toString();
    final loaded = ref.watch(centerTemplatesProvider);
    final notes = ref.watch(noteTemplatesProvider);
    final formKind = _formKind;
    final choosing = _choosing;
    final failure = _failure;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);

    Widget back() => Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton.icon(
        onPressed: _busy ? null : _leave,
        icon: const Icon(Icons.chevron_left),
        label: Text(l10n.settingsDocuments),
      ),
    );

    Widget row(CenterTemplate template, String name) {
      final state = templateState(l10n, locale, template);
      return _DocumentRow(
        name: name,
        tag: StatusTag(state.label, tone: state.tone),
        // De un consentimiento en uso se dice también cada cuánto se firma.
        detail:
            template.kind == TemplateKind.consent &&
                template.active &&
                template.current != null
            ? [?state.detail, consentValidityText(l10n, template)].join(' · ')
            : state.detail,
        // Un texto nuevo de la plataforma solo avisa; los cambios sin publicar piden algo.
        flag: template.libraryUpdate
            ? StatusTag(l10n.documentsFlagLibrary, tone: StatusTone.info)
            : template.current != null && template.pendingChanges
            ? StatusTag(l10n.documentsFlagPending, tone: StatusTone.attention)
            : null,
        muted: !template.active,
        action: l10n.documentsOpen,
        onTap: () => _open(template.kind, id: template.id),
      );
    }

    /// Los de una clase de la que hay varios: los que se usan, y los que ya no, plegados.
    List<Widget> many(CenterTemplates templates, TemplateKind kind) {
      final all = templates.of(kind);
      final retired = [
        for (final template in all)
          if (!template.active) row(template, template.name),
      ];
      return [
        for (final template in all)
          if (template.active) ...[
            const Divider(height: 1, color: AppColors.line),
            row(template, template.name),
          ],
        if (retired.isNotEmpty) ...[
          const Divider(height: 1, color: AppColors.line),
          FoldedSection(
            title: l10n.documentsRetiredCount(retired.length),
            children: [
              for (final row in retired) ...[
                const Divider(height: 1, color: AppColors.line),
                row,
              ],
            ],
          ),
        ],
      ];
    }

    /// Cómo se titula uno nuevo de los que hay varios.
    String newName(TemplateKind kind) => kind == TemplateKind.consent
        ? l10n.documentsNewConsent
        : l10n.documentsNewTreatmentQuestions;

    /// El único de su clase: el que se usa o, si se dejó de usar, ese, porque uno nuevo
    /// se llamaría igual. Si no hay ninguno, se ofrece añadirlo.
    Widget single(CenterTemplates templates, TemplateKind kind) =>
        switch (templates.of(kind).firstOrNull) {
          final template? => row(template, templateKindName(l10n, kind)),
          null => _DocumentRow(
            name: templateKindName(l10n, kind),
            detail: l10n.documentsMissing,
            muted: true,
            action: l10n.documentsAdd,
            onTap: () => _add(templates, kind),
          ),
        };

    final List<Widget> content;
    if (formKind != null) {
      final id = _openId;
      final template = id == null || !loaded.hasValue
          ? null
          : loaded.requireValue.byId(id);
      content = [
        back(),
        const SizedBox(height: 8),
        Text(
          formKind.single
              ? templateKindName(l10n, formKind)
              : template?.name ?? newName(formKind),
          style: text.headlineMedium,
        ),
        const SizedBox(height: 18),
        DocumentForm(
          key: ValueKey(_opened),
          kind: formKind,
          template: template,
          onCreated: (created) => setState(() => _openId = created),
          onDiscarded: _backToList,
        ),
      ];
    } else if (_noteOpen) {
      final id = _noteId;
      final template = id == null || !notes.hasValue
          ? null
          : notes.requireValue.where((note) => note.id == id).firstOrNull;
      content = [
        back(),
        const SizedBox(height: 8),
        Text(template?.data.name ?? l10n.notesNew, style: text.headlineMedium),
        const SizedBox(height: 18),
        SessionNoteForm(
          key: ValueKey(_opened),
          template: template,
          onCreated: (created) => setState(() => _noteId = created),
        ),
      ];
    } else if (choosing != null && loaded.hasValue) {
      content = [
        back(),
        const SizedBox(height: 8),
        Text(
          choosing.single
              ? templateKindName(l10n, choosing)
              : newName(choosing),
          style: text.headlineMedium,
        ),
        const SizedBox(height: 18),
        SettingsFrame(
          title: l10n.documentsChooseCard,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.documentsChooseHint, style: muted),
              const SizedBox(height: 6),
              for (final start in loaded.requireValue.startingPoints(
                choosing,
              )) ...[
                const Divider(height: 1, color: AppColors.line),
                _DocumentRow(
                  name: start.name,
                  action: l10n.documentsUseThis,
                  onTap: _busy ? null : () => _copy(start),
                ),
              ],
              const Divider(height: 1, color: AppColors.line),
              const SizedBox(height: 12),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: OutlinedButton(
                  onPressed: _busy ? null : () => _open(choosing),
                  child: Text(l10n.documentsStartBlank),
                ),
              ),
              if (failure != null) ...[
                const SizedBox(height: 12),
                NoticeBanner(text: settingsFailureText(l10n, failure)),
              ],
            ],
          ),
        ),
      ];
    } else {
      content = [
        Text(l10n.settingsDocuments, style: text.headlineMedium),
        const SizedBox(height: 18),
        SettingsCard(
          title: l10n.documentsEveryClientCard,
          value: loaded,
          onRetry: () => ref.invalidate(centerTemplatesProvider),
          builder: (templates) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.documentsEveryClientHint, style: muted),
              const SizedBox(height: 6),
              for (final kind in TemplateKind.values)
                if (kind.forEveryClient &&
                    (kind != TemplateKind.photoAuthorization ||
                        widget.clinicalPhotos)) ...[
                  const Divider(height: 1, color: AppColors.line),
                  single(templates, kind),
                ],
            ],
          ),
        ),
        // Los consentimientos son de cualquier centro; lo demás, de la ficha clínica.
        const SizedBox(height: 14),
        SettingsCard(
          title: l10n.documentsConsentsCard,
          value: loaded,
          onRetry: () => ref.invalidate(centerTemplatesProvider),
          builder: (templates) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.documentsConsentsHint, style: muted),
              const SizedBox(height: 6),
              ...many(templates, TemplateKind.consent),
              const Divider(height: 1, color: AppColors.line),
              const SizedBox(height: 12),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: OutlinedButton(
                  onPressed: () => _add(templates, TemplateKind.consent),
                  child: Text(l10n.documentsAddConsent),
                ),
              ),
            ],
          ),
        ),
        if (widget.clinicalRecord) ...[
          // Lo de cada tratamiento va junto a sus consentimientos; lo de salud, aparte:
          // es uno solo, y vale para todos los servicios que lo piden.
          const SizedBox(height: 14),
          SettingsCard(
            title: l10n.documentsTreatmentCard,
            value: loaded,
            onRetry: () => ref.invalidate(centerTemplatesProvider),
            builder: (templates) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.documentsTreatmentHint, style: muted),
                const SizedBox(height: 6),
                ...many(templates, TemplateKind.treatmentQuestions),
                const Divider(height: 1, color: AppColors.line),
                const SizedBox(height: 12),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: OutlinedButton(
                    onPressed: () =>
                        _add(templates, TemplateKind.treatmentQuestions),
                    child: Text(l10n.documentsAddTreatmentQuestions),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SettingsCard(
            title: l10n.documentsHealthCard,
            value: loaded,
            onRetry: () => ref.invalidate(centerTemplatesProvider),
            builder: (templates) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.documentsHealthHint, style: muted),
                const SizedBox(height: 6),
                const Divider(height: 1, color: AppColors.line),
                single(templates, TemplateKind.healthQuestionnaire),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SettingsCard(
            title: l10n.notesCard,
            value: notes,
            onRetry: () => ref.invalidate(noteTemplatesProvider),
            builder: (templates) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.notesHint, style: muted),
                const SizedBox(height: 6),
                for (final template in templates)
                  if (template.active) ...[
                    const Divider(height: 1, color: AppColors.line),
                    _DocumentRow(
                      name: template.data.name,
                      detail: template.data.fields
                          .map((field) => field.label)
                          .join(' · '),
                      action: l10n.documentsOpen,
                      onTap: () => _openNote(id: template.id),
                    ),
                  ],
                if (templates.any((template) => !template.active)) ...[
                  const Divider(height: 1, color: AppColors.line),
                  FoldedSection(
                    title: l10n.documentsRetiredCount(
                      templates.where((template) => !template.active).length,
                    ),
                    children: [
                      for (final template in templates)
                        if (!template.active) ...[
                          const Divider(height: 1, color: AppColors.line),
                          _DocumentRow(
                            name: template.data.name,
                            tag: StatusTag(
                              l10n.documentsRetired,
                              tone: StatusTone.inactive,
                            ),
                            muted: true,
                            action: l10n.documentsOpen,
                            onTap: () => _openNote(id: template.id),
                          ),
                        ],
                    ],
                  ),
                ],
                const Divider(height: 1, color: AppColors.line),
                const SizedBox(height: 12),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: OutlinedButton(
                    onPressed: _openNote,
                    child: Text(l10n.notesAdd),
                  ),
                ),
              ],
            ),
          ),
        ],
      ];
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(40, 32, 40, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: content,
      ),
    );
  }
}

/// Una fila de la lista: el nombre, en qué está y qué se puede hacer con él.
class _DocumentRow extends StatelessWidget {
  const _DocumentRow({
    required this.name,
    required this.action,
    required this.onTap,
    this.tag,
    this.detail,
    this.flag,
    this.muted = false,
  });

  final String name;

  /// En qué está; y, al lado, lo que conviene saber de ello.
  final StatusTag? tag;
  final String? detail;

  /// Algo que pide atención: un texto nuevo de la plataforma, cambios sin publicar.
  final StatusTag? flag;
  final bool muted;
  final String action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tag = this.tag;
    final detail = this.detail;
    final flag = this.flag;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: text.titleMedium?.copyWith(
                    color: muted ? AppColors.inkMuted : AppColors.ink,
                  ),
                ),
                if (tag != null || detail != null) ...[
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 10,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ?tag,
                      if (detail != null)
                        Text(
                          detail,
                          style: text.bodyMedium?.copyWith(
                            color: AppColors.inkMuted,
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (flag != null)
            Padding(padding: const EdgeInsets.only(left: 12), child: flag),
          const SizedBox(width: 8),
          TextButton(onPressed: onTap, child: Text(action)),
        ],
      ),
    );
  }
}
