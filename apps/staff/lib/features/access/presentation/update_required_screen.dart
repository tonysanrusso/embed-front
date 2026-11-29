import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../application/session_controller.dart';
import 'widgets/brand_panel.dart';

/// Lo único que se ve con una app más antigua que la mínima que el servidor admite.
class UpdateRequiredScreen extends ConsumerWidget {
  const UpdateRequiredScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: Row(
        children: [
          const BrandPanel(),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Padding(
                  padding: const EdgeInsets.all(56),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(l10n.updateTitle, style: text.headlineLarge),
                      const SizedBox(height: 12),
                      Text(l10n.updateBody, style: text.bodyLarge),
                      const SizedBox(height: 32),
                      OutlinedButton(
                        onPressed: ref
                            .read(sessionControllerProvider.notifier)
                            .retryAfterUpdate,
                        child: Text(l10n.retry),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
