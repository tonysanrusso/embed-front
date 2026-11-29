import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/client_import_editor.dart';
import '../../domain/model/client_import.dart';
import '../../domain/model/settings_failure.dart';
import 'settings_card.dart';
import 'settings_failure_text.dart';

/// El apartado «Importar fichas»: traer de una vez las que el centro ya tiene en un Excel
/// o en un CSV. Primero se elige el archivo y se ve cómo se ha leído; hasta que no se
/// confirma no se crea nada. Lo que no vale se corrige en el archivo, no aquí.
class ClientImportPane extends ConsumerStatefulWidget {
  const ClientImportPane({super.key});

  @override
  ConsumerState<ClientImportPane> createState() => _ClientImportPaneState();
}

/// Lo que quedó de la última importación.
typedef _Done = ({int created, int invalid, int skipped});

class _ClientImportPaneState extends ConsumerState<ClientImportPane> {
  /// Cuántas filas se enseñan de entrada, y de cuántas en cuántas se enseñan más.
  static const _page = 50;

  ClientImportPreview? _preview;
  ImportRowStatus _group = ImportRowStatus.invalid;
  int _shown = _page;
  bool _withDuplicates = false;
  _Done? _done;

  bool _busy = false;
  bool _templateSaved = false;
  SettingsFailure? _failure;

  Future<void> _run(
    Future<void> Function(ClientImportEditor editor) action,
  ) async {
    setState(() {
      _busy = true;
      _failure = null;
      _templateSaved = false;
    });
    try {
      await action(ref.read(clientImportEditorProvider));
    } on SettingsFailure catch (failure) {
      _failure = failure;
    }
    if (mounted) {
      setState(() => _busy = false);
    }
  }

  void _saveTemplate() =>
      _run((editor) async => _templateSaved = await editor.saveTemplate());

  void _pick() => _run((editor) async {
    final preview = await editor.pick();
    if (preview == null) {
      return;
    }
    _preview = preview;
    _done = null;
    _withDuplicates = false;
    _shown = _page;
    // Primero lo que pide atención.
    _group = ImportRowStatus.values.firstWhere(
      (status) => preview.count(status) > 0,
      orElse: () => ImportRowStatus.valid,
    );
  });

  void _confirm(ClientImportPreview preview) => _run((editor) async {
    final withDuplicates = _withDuplicates;
    final created = await editor.confirm(
      preview,
      includeDuplicates: withDuplicates,
    );
    _done = (
      created: created,
      invalid: preview.count(ImportRowStatus.invalid),
      // Lo que se contaba con importar y el servidor, al volver a mirar, se ha saltado.
      skipped:
          preview.rows.length -
          preview.count(ImportRowStatus.invalid) -
          created,
    );
    _preview = null;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final preview = _preview;
    final done = _done;
    final failure = _failure;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(40, 32, 40, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.settingsImport, style: text.headlineMedium),
          const SizedBox(height: 18),
          if (failure != null) ...[
            NoticeBanner(text: settingsFailureText(l10n, failure)),
            const SizedBox(height: 14),
          ],
          if (done != null) ...[
            SettingsFrame(
              title: l10n.importDoneCard,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.importDone(done.created),
                    style: text.titleLarge?.copyWith(color: AppColors.success),
                  ),
                  if (done.invalid > 0 || done.skipped > 0) ...[
                    const SizedBox(height: 6),
                    Text(
                      [
                        if (done.invalid > 0)
                          l10n.importLeftInvalid(done.invalid),
                        if (done.skipped > 0)
                          l10n.importLeftSkipped(done.skipped),
                        if (done.invalid > 0) l10n.importFixAndRetry,
                      ].join(' '),
                      style: muted,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],
          if (preview == null)
            SettingsFrame(
              title: l10n.importFileCard,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.importAbout, style: muted),
                  const SizedBox(height: 8),
                  Text(l10n.importAboutPreview, style: muted),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _templateSaved
                            ? Text(
                                l10n.importTemplateSaved,
                                style: text.bodyMedium?.copyWith(
                                  color: AppColors.success,
                                ),
                              )
                            : const SizedBox(),
                      ),
                      const SizedBox(width: 14),
                      OutlinedButton(
                        onPressed: _busy ? null : _saveTemplate,
                        child: Text(l10n.importSaveTemplate),
                      ),
                      const SizedBox(width: 10),
                      FilledButton(
                        onPressed: _busy ? null : _pick,
                        child: Text(
                          done == null
                              ? l10n.importPick
                              : l10n.importPickAnother,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            )
          else
            _previewCard(context, preview),
        ],
      ),
    );
  }

  Widget _previewCard(BuildContext context, ClientImportPreview preview) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final rows = preview.of(_group);
    final duplicates = preview.count(ImportRowStatus.duplicate);
    final importable = preview.importable(withDuplicates: _withDuplicates);

    String why(ImportRow row) => switch (row.status) {
      ImportRowStatus.invalid => row.problems.join(' · '),
      ImportRowStatus.duplicate => switch ((
        row.duplicateOfName,
        row.duplicateOfRow,
      )) {
        (final name?, _) => l10n.importSameAsClient(name),
        (_, final number?) => l10n.importSameAsRow(number),
        _ => l10n.importSameAsUnknown,
      },
      ImportRowStatus.valid => '',
    };

    return SettingsFrame(
      title: l10n.importPreviewCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(preview.fileName, style: text.titleMedium),
                    Text(
                      l10n.importRowsRead(preview.rows.length),
                      style: muted,
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: _busy ? null : _pick,
                child: Text(l10n.importPickAnother),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final status in ImportRowStatus.values)
                OptionButton(
                  pill: true,
                  label: switch (status) {
                    ImportRowStatus.invalid => l10n.importGroupInvalid(
                      preview.count(status),
                    ),
                    ImportRowStatus.duplicate => l10n.importGroupDuplicate(
                      preview.count(status),
                    ),
                    ImportRowStatus.valid => l10n.importGroupValid(
                      preview.count(status),
                    ),
                  },
                  selected: _group == status,
                  onTap: () => setState(() {
                    _group = status;
                    _shown = _page;
                  }),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (rows.isEmpty) ...[
            const Divider(height: 1, color: AppColors.line),
            const SizedBox(height: 12),
            Text(l10n.importGroupEmpty, style: muted),
            const SizedBox(height: 12),
          ],
          for (final row in rows.take(_shown)) ...[
            const Divider(height: 1, color: AppColors.line),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 76,
                    child: Text(l10n.importRowNumber(row.number), style: muted),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          row.name ?? l10n.importNoName,
                          style: text.titleMedium,
                        ),
                        Text(row.phone ?? l10n.importNoPhone, style: muted),
                        if (row.status != ImportRowStatus.valid) ...[
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 10,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              // La que no vale no entra; la repetida, solo si se pide.
                              if (row.status == ImportRowStatus.invalid)
                                StatusTag(
                                  l10n.importStateInvalid,
                                  tone: StatusTone.critical,
                                )
                              else
                                StatusTag(
                                  l10n.importStateDuplicate,
                                  tone: StatusTone.attention,
                                ),
                              Text(why(row), style: muted),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (rows.length > _shown) ...[
            const Divider(height: 1, color: AppColors.line),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: () => setState(() => _shown += _page),
                child: Text(l10n.importShowMore(rows.length - _shown)),
              ),
            ),
          ],
          const Divider(height: 1, color: AppColors.line),
          if (duplicates > 0) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.importWithDuplicates, style: text.titleMedium),
                      Text(l10n.importWithDuplicatesHint, style: muted),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Switch(
                  value: _withDuplicates,
                  onChanged: _busy
                      ? null
                      : (value) => setState(() => _withDuplicates = value),
                ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  importable == 0 ? l10n.importNothing : l10n.importPrivacyHint,
                  style: muted,
                ),
              ),
              const SizedBox(width: 14),
              FilledButton(
                onPressed: _busy || importable == 0
                    ? null
                    : () => _confirm(preview),
                child: Text(l10n.importConfirm(importable)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
