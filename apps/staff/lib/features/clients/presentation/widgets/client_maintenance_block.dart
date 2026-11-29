import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/client_editor.dart';
import '../../application/clients_ports.dart';
import '../../domain/model/client_profile.dart';
import '../../domain/model/clients_failure.dart';
import 'clients_failure_text.dart';

/// Lo que una administradora hace con una ficha cuando la clienta ejerce sus derechos o
/// está repetida: exportar sus datos, fusionarla con su duplicada y suprimir sus datos.
class ClientMaintenanceBlock extends ConsumerStatefulWidget {
  const ClientMaintenanceBlock({
    required this.profile,
    required this.onSeeExports,
    required this.onMerge,
    required this.onSuppressed,
    super.key,
  });

  final ClientProfile profile;

  /// Abre la lista de copias, donde el archivo pedido se guarda cuando está listo.
  final VoidCallback onSeeExports;

  /// Abre la búsqueda de la ficha duplicada.
  final VoidCallback onMerge;

  /// Sus datos se han suprimido: la ficha ya no tiene nada que enseñar.
  final VoidCallback onSuppressed;

  @override
  ConsumerState<ClientMaintenanceBlock> createState() =>
      _ClientMaintenanceBlockState();
}

/// Lo que se estaba intentando cuando algo no ha salido.
enum _Task { export, suppress }

class _ClientMaintenanceBlockState
    extends ConsumerState<ClientMaintenanceBlock> {
  /// El archivo ya se ha pedido y se está preparando.
  bool _exportRequested = false;

  /// Se ha pedido suprimir y falta confirmarlo.
  bool _confirming = false;

  /// La confirmación de suprimir, para dejarla a la vista entera.
  final _confirmKey = GlobalKey();
  bool _busy = false;
  ({_Task task, Object failure})? _failed;

  Future<void> _run(_Task task, Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _failed = null;
    });
    try {
      await action();
    } on ClientsFailure catch (failure) {
      _failed = (task: task, failure: failure);
    }
    if (mounted) {
      setState(() => _busy = false);
    }
  }

  void _askToSuppress() {
    setState(() {
      _confirming = true;
      _failed = null;
    });
    // La confirmación es más alta que la fila que sustituye, y está al final de la
    // ficha: se baja hasta sus botones, que si no quedan fuera de la pantalla.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final shown = _confirmKey.currentContext;
      if (shown != null) {
        Scrollable.ensureVisible(
          shown,
          duration: const Duration(milliseconds: 200),
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        );
      }
    });
  }

  Future<void> _export() => _run(_Task.export, () async {
    await ref.read(clientsGatewayProvider).requestExport(widget.profile.id);
    _exportRequested = true;
  });

  Future<void> _suppress() {
    _confirming = false;
    return _run(_Task.suppress, () async {
      await ref.read(clientEditorProvider).suppress(widget.profile.id);
      widget.onSuppressed();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final failed = _failed;

    Widget row({
      required String title,
      required String about,
      required Widget action,
    }) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: text.titleMedium),
                const SizedBox(height: 2),
                Text(about, style: muted),
              ],
            ),
          ),
          const SizedBox(width: 16),
          action,
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (failed != null) ...[
          NoticeBanner(
            text: clientsFailureText(
              l10n,
              failed.failure,
              fallback: switch (failed.task) {
                _Task.export => l10n.clientExportError,
                _Task.suppress => l10n.clientSuppressError,
              },
            ),
          ),
          const SizedBox(height: 4),
        ],
        row(
          title: l10n.clientExportTitle,
          about: _exportRequested
              ? l10n.clientExportRequested
              : l10n.clientExportAbout,
          action: _exportRequested
              ? FilledButton(
                  onPressed: widget.onSeeExports,
                  child: Text(l10n.clientExportSee),
                )
              : OutlinedButton(
                  onPressed: _busy ? null : _export,
                  child: Text(l10n.clientExportAction),
                ),
        ),
        const Divider(height: 1),
        row(
          title: l10n.clientMergeTitle,
          about: l10n.clientMergeAbout,
          action: OutlinedButton(
            onPressed: _busy ? null : widget.onMerge,
            child: Text(l10n.clientMergeAction),
          ),
        ),
        const Divider(height: 1),
        if (_confirming)
          Padding(
            key: _confirmKey,
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.clientSuppressQuestion(widget.profile.fullName),
                  style: text.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(l10n.clientSuppressWarning, style: text.bodyMedium),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => setState(() => _confirming = false),
                      child: Text(l10n.cancel),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: _suppress,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.danger,
                      ),
                      child: Text(l10n.clientSuppressConfirm),
                    ),
                  ],
                ),
              ],
            ),
          )
        else
          row(
            title: l10n.clientSuppressTitle,
            about: l10n.clientSuppressAbout,
            action: OutlinedButton(
              onPressed: _busy ? null : _askToSuppress,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.danger,
                side: const BorderSide(color: AppColors.danger, width: 1.5),
              ),
              child: Text(l10n.clientSuppressAction),
            ),
          ),
      ],
    );
  }
}
