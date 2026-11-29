import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/data_exports_editor.dart';
import '../../application/settings_ports.dart';
import '../../domain/model/data_exports.dart';
import '../../domain/model/settings_failure.dart';
import 'settings_card.dart';
import 'settings_failure_text.dart';
import 'spoken_moment.dart';

/// Lo que pesa un archivo, como se lee: «84 KB», «12,4 MB», «1,2 GB».
String fileSizeText(String locale, int bytes) {
  const kb = 1024;
  const mb = kb * 1024;
  const gb = mb * 1024;
  final decimal = NumberFormat('#,##0.#', locale);
  if (bytes >= gb) {
    return '${decimal.format(bytes / gb)} GB';
  }
  if (bytes >= mb) {
    return '${decimal.format(bytes / mb)} MB';
  }
  // Por debajo de un KB también se dice 1 KB: nadie cuenta bytes.
  return '${NumberFormat('#,##0', locale).format((bytes / kb).ceil())} KB';
}

/// El apartado «Copia de los datos»: pedir un archivo con todo lo del centro y guardarlo
/// fuera de la app, y ver quién ha pedido copias. La copia no se genera al momento: se
/// prepara aparte y la lista dice cuándo está lista.
class DataExportsPane extends ConsumerStatefulWidget {
  const DataExportsPane({super.key});

  @override
  ConsumerState<DataExportsPane> createState() => _DataExportsPaneState();
}

class _DataExportsPaneState extends ConsumerState<DataExportsPane> {
  /// Cuántas copias se enseñan de entrada. Las que importan son las últimas.
  static const _recent = 5;

  /// Cada cuánto se vuelve a mirar mientras alguna se prepara.
  static const _pollEvery = Duration(seconds: 3);

  Timer? _poll;
  bool _allShown = false;
  bool _requesting = false;

  /// La copia que se está descargando, y cuánto lleva: de 0 a 1, o `null` si no se sabe.
  String? _savingId;
  double? _progress;

  /// La que se acaba de guardar.
  String? _savedId;
  SettingsFailure? _failure;

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  /// Mientras alguna se prepara, la lista se vuelve a leer sola.
  void _watch(AsyncValue<DataExports> exports) {
    _poll?.cancel();
    _poll = exports.value?.anyPreparing ?? false
        ? Timer(_pollEvery, () => ref.invalidate(dataExportsProvider))
        : null;
  }

  Future<void> _request() async {
    setState(() {
      _requesting = true;
      _failure = null;
      _savedId = null;
    });
    try {
      await ref.read(dataExportsEditorProvider).requestCenterExport();
      await ref.read(dataExportsProvider.future);
    } on SettingsFailure catch (failure) {
      _failure = failure;
    }
    if (mounted) {
      setState(() => _requesting = false);
    }
  }

  Future<void> _save(DataExport export) async {
    setState(() {
      _savingId = export.id;
      _progress = 0;
      _failure = null;
      _savedId = null;
    });
    try {
      final saved = await ref
          .read(dataExportsEditorProvider)
          .save(
            export,
            onProgress: (fraction) {
              if (mounted) {
                setState(() => _progress = fraction);
              }
            },
          );
      _savedId = saved ? export.id : null;
    } on SettingsFailure catch (failure) {
      _failure = failure;
    }
    if (mounted) {
      setState(() => _savingId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final loaded = ref.watch(dataExportsProvider);
    ref.listen(dataExportsProvider, (_, next) => _watch(next));
    final failure = _failure;
    final now = DateTime.now();
    final preparing = loaded.value?.centerPreparing ?? false;

    /// En qué está una copia y, aparte, lo que hay que saber de ella.
    (String, StatusTone, String?) state(DataExport export) {
      // Lo que pesa la que está lista y hasta cuándo se puede guardar.
      final ready = switch (export.availableUntil) {
        final until? => l10n.dataReadyUntil(
          fileSizeText(locale, export.sizeBytes),
          DateFormat.yMMMd(locale).format(until),
        ),
        null => fileSizeText(locale, export.sizeBytes),
      };
      return switch (export.status) {
        DataExportStatus.preparing => (
          l10n.dataStatePreparing,
          StatusTone.active,
          null,
        ),
        DataExportStatus.failed => (
          l10n.dataStateFailed,
          StatusTone.critical,
          l10n.dataFailedHint,
        ),
        DataExportStatus.expired => (
          l10n.dataStateExpired,
          StatusTone.inactive,
          l10n.dataExpiredHint,
        ),
        DataExportStatus.ready when export.id == _savingId => (
          switch (_progress) {
            final fraction? => l10n.dataDownloading((fraction * 100).floor()),
            null => l10n.dataDownloadingUnknown,
          },
          StatusTone.active,
          ready,
        ),
        DataExportStatus.ready => (
          export.id == _savedId ? l10n.dataSaved : l10n.dataStateReady,
          StatusTone.positive,
          ready,
        ),
      };
    }

    Widget row(DataExport export) {
      final gone = export.status == DataExportStatus.expired;
      final (label, tone, detail) = state(export);
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    export.wholeCenter
                        ? l10n.dataWholeCenter
                        : switch (export.clientName) {
                            final name? => l10n.dataClientFile(name),
                            null => l10n.dataClientFileUnnamed,
                          },
                    style: text.titleMedium?.copyWith(
                      color: gone ? AppColors.inkMuted : AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.dataRequestedBy(
                      export.requestedBy,
                      spokenMoment(l10n, locale, export.requestedAt, now),
                    ),
                    style: muted,
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 10,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      StatusTag(label, tone: tone),
                      if (detail != null) Text(detail, style: muted),
                    ],
                  ),
                ],
              ),
            ),
            if (export.status == DataExportStatus.ready) ...[
              const SizedBox(width: 12),
              OutlinedButton(
                // De una en una: cada descarga ocupa la red y el disco.
                onPressed: _savingId == null ? () => _save(export) : null,
                child: Text(l10n.dataSave),
              ),
            ],
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(40, 32, 40, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.settingsData, style: text.headlineMedium),
          const SizedBox(height: 18),
          SettingsFrame(
            title: l10n.dataCenterCard,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.dataCenterHint, style: muted),
                const SizedBox(height: 12),
                NoticeBanner(text: l10n.dataSensitive, blocking: false),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: preparing
                          ? Text(l10n.dataPreparingHint, style: muted)
                          : const SizedBox(),
                    ),
                    const SizedBox(width: 14),
                    FilledButton(
                      onPressed: _requesting || preparing || !loaded.hasValue
                          ? null
                          : _request,
                      child: Text(l10n.dataPrepare),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SettingsCard(
            title: l10n.dataListCard,
            value: loaded,
            onRetry: () => ref.invalidate(dataExportsProvider),
            builder: (exports) {
              final earlier = exports.all.length - _recent;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.dataListHint, style: muted),
                  const SizedBox(height: 6),
                  if (exports.all.isEmpty) ...[
                    const Divider(height: 1, color: AppColors.line),
                    const SizedBox(height: 12),
                    Text(l10n.dataListEmpty, style: muted),
                  ],
                  for (final export
                      in _allShown
                          ? exports.all
                          : exports.all.take(_recent)) ...[
                    const Divider(height: 1, color: AppColors.line),
                    row(export),
                  ],
                  if (failure != null) ...[
                    NoticeBanner(text: settingsFailureText(l10n, failure)),
                    const SizedBox(height: 10),
                  ],
                  if (earlier > 0 && !_allShown) ...[
                    const Divider(height: 1, color: AppColors.line),
                    const SizedBox(height: 8),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton(
                        onPressed: () => setState(() => _allShown = true),
                        child: Text(l10n.dataShowEarlier(earlier)),
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
