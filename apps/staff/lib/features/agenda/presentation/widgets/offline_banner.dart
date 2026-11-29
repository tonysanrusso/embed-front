import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/offline_desk.dart';
import '../../domain/model/offline_action.dart';

/// Lo que la agenda dice de la conexión, bajo su barra: que no hay y qué se puede seguir
/// haciendo; cuánto hay apuntado por enviar; y, al volver, qué se ha enviado y qué no se
/// pudo aplicar. Con conexión y sin nada que contar, no ocupa sitio.
class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final state = ref.watch(offlineDeskProvider);
    final rejected = state.rejected;

    if (state.offline) {
      return _strip(
        color: AppColors.warningSoft,
        child: Text(
          state.pending.isEmpty
              ? l10n.offlineNotice
              : l10n.offlineNoticePending(state.pending.length),
          style: text.bodyMedium?.copyWith(
            color: AppColors.warning,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    }
    if (state.pending.isNotEmpty) {
      // Quedó algo de una vez anterior, o el envío ha fallado: sale en la próxima.
      return _strip(
        color: AppColors.warningSoft,
        child: Text(
          l10n.offlineSending(state.pending.length),
          style: text.bodyMedium?.copyWith(color: AppColors.warning),
        ),
      );
    }
    if (state.report.isEmpty) {
      return const SizedBox.shrink();
    }
    return _strip(
      color: rejected.isEmpty ? AppColors.mist : AppColors.dangerSoft,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rejected.isEmpty
                      ? l10n.offlineSynced(state.report.length)
                      : l10n.offlineSyncedSome(
                          state.report.length - rejected.length,
                          rejected.length,
                        ),
                  style: text.bodyMedium?.copyWith(
                    color: rejected.isEmpty ? AppColors.ink : AppColors.danger,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                for (final outcome in rejected)
                  Text(
                    l10n.offlineRejected(
                      switch (outcome.action.kind) {
                        OfflineActionKind.arrived => l10n.offlineArrived,
                        OfflineActionKind.lineStarted => l10n.offlineStarted,
                        OfflineActionKind.lineFinished => l10n.offlineFinished,
                      },
                      outcome.action.about,
                      outcome.why ?? l10n.offlineNoReason,
                    ),
                    style: text.bodyMedium?.copyWith(color: AppColors.danger),
                  ),
              ],
            ),
          ),
          TextButton(
            onPressed: ref.read(offlineDeskProvider.notifier).dismissReport,
            child: Text(l10n.offlineDismiss),
          ),
        ],
      ),
    );
  }

  static Widget _strip({required Color color, required Widget child}) =>
      Semantics(
        liveRegion: true,
        child: Container(
          width: double.infinity,
          color: color,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
          child: child,
        ),
      );
}
