import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/side_panel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/widgets/load_error_row.dart';
import '../../../../core/ui/widgets/panel_text_field.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/center_editor.dart';
import '../../application/centers_ports.dart';
import '../../domain/model/center_deletion_preview.dart';
import '../../domain/model/center_detail.dart';
import '../../domain/model/centers_failure.dart';
import 'centers_failure_text.dart';

/// Eliminar un centro con todo lo suyo. Antes de nada enseña lo que tiene y qué pasa con
/// cada cuenta de acceso; no se elimina hasta escribir su nombre, porque no se puede
/// deshacer.
class DeleteCenterPanel extends ConsumerStatefulWidget {
  const DeleteCenterPanel({
    required this.center,
    required this.onClose,
    required this.onDeleted,
    super.key,
  });

  final CenterDetail center;

  /// Se cierra sin eliminar.
  final VoidCallback onClose;

  /// El centro ya no existe.
  final VoidCallback onDeleted;

  @override
  ConsumerState<DeleteCenterPanel> createState() => _DeleteCenterPanelState();
}

class _DeleteCenterPanelState extends ConsumerState<DeleteCenterPanel> {
  final _name = TextEditingController();
  bool _busy = false;
  CentersFailure? _failure;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      await ref.read(centerEditorProvider).delete(widget.center.id, _name.text);
      if (mounted) {
        widget.onDeleted();
      }
    } on CentersFailure catch (failure) {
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
    final locale = Localizations.localeOf(context).toString();
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final center = widget.center;
    final loading = ref.watch(centerDeletionPreviewProvider(center.id));
    final preview = loading.value;
    final failure = _failure;
    final exportedAt = preview?.lastFullExportAt;

    // Como en la tarjeta de uso: cuánto, y debajo de qué.
    Widget figure(int count, String label) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$count', style: text.headlineMedium),
          Text(label, style: text.bodySmall),
        ],
      ),
    );

    return SidePanel(
      onDismiss: _busy ? null : widget.onClose,
      children: [
        Text(
          l10n.centerDeleteAsk(center.tradeName),
          style: text.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(l10n.centerDeleteAbout, style: muted),
        const SizedBox(height: 22),
        if (preview == null && loading.hasError)
          LoadErrorRow(
            text: l10n.centerDeletePreviewError,
            onRetry: () =>
                ref.invalidate(centerDeletionPreviewProvider(center.id)),
          )
        else if (preview == null)
          const Padding(
            padding: EdgeInsets.all(40),
            child: Center(child: CircularProgressIndicator()),
          )
        else ...[
          Text(l10n.centerDeleteHas, style: text.labelSmall),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              figure(
                preview.clients,
                l10n.centerDeleteClients(preview.clients),
              ),
              figure(
                preview.appointments,
                l10n.centerUsageAppointments(preview.appointments),
              ),
              figure(preview.sales, l10n.centerDeleteSales(preview.sales)),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              figure(
                preview.signedDocuments,
                l10n.centerDeleteSignedDocuments(preview.signedDocuments),
              ),
              figure(preview.photos, l10n.centerDeletePhotos(preview.photos)),
              figure(preview.devices, l10n.centerUsageDevices(preview.devices)),
            ],
          ),
          const SizedBox(height: 22),
          Text(l10n.centerDeleteAccounts, style: text.labelSmall),
          const SizedBox(height: 8),
          if (preview.accounts.isEmpty)
            Text(l10n.centerDeleteNoAccounts, style: muted),
          for (final account in preview.accounts)
            _AccountRow(key: ValueKey(account.email), account: account),
          const SizedBox(height: 22),
          // Sus datos son suyos: si no se los ha llevado, se dice antes de borrarlos.
          if (exportedAt == null)
            NoticeBanner(text: l10n.centerDeleteNeverExported, blocking: false)
          else
            Text(
              l10n.centerDeleteExported(
                DateFormat.yMMMd(locale).format(exportedAt),
              ),
              style: muted,
            ),
          const SizedBox(height: 22),
          PanelTextField(
            controller: _name,
            label: l10n.centerDeleteConfirmLabel,
            // Al escribir cambia si se puede eliminar.
            onChanged: (_) => setState(() {}),
          ),
          if (failure != null) ...[
            NoticeBanner(
              text: centersFailureText(
                l10n,
                failure,
                fallback: l10n.centerDeleteError,
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (_busy) ...[
            Text(l10n.centerDeleting, style: muted),
            const SizedBox(height: 12),
          ],
        ],
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(
              onPressed: _busy ? null : widget.onClose,
              child: Text(l10n.cancel),
            ),
            if (preview != null) ...[
              const SizedBox(width: 10),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.danger,
                ),
                onPressed: _busy || !preview.confirmedBy(_name.text)
                    ? null
                    : _delete,
                child: Text(l10n.centerDeleteConfirm),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// Una cuenta de acceso: de quién es y si se elimina o se conserva.
class _AccountRow extends StatelessWidget {
  const _AccountRow({required this.account, super.key});

  final DeletionAccount account;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.mist)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(account.fullName, style: text.bodyLarge),
            Text(account.email, style: muted),
            const SizedBox(height: 2),
            Text(
              account.kept
                  ? l10n.centerDeleteAccountKept
                  : l10n.centerDeleteAccountRemoved,
              style: text.bodyMedium?.copyWith(
                color: account.kept ? AppColors.inkMuted : AppColors.danger,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
