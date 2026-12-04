import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../l10n/app_localizations.dart';

/// Una tarjeta de un apartado de Ajustes: su título y lo suyo, o que se está cargando, o
/// que no se ha podido cargar, con su reintento.
class SettingsCard<T> extends StatelessWidget {
  const SettingsCard({
    required this.value,
    required this.onRetry,
    required this.builder,
    this.title,
    super.key,
  });

  /// Sin título cuando lo que lleva ya dice qué es.
  final String? title;
  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final Widget Function(T value) builder;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return SettingsFrame(
      title: title,
      child: value.hasValue
          ? builder(value.requireValue)
          : value.hasError
          ? Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.settingsLoadError,
                    style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
                  ),
                ),
                TextButton(onPressed: onRetry, child: Text(l10n.retry)),
              ],
            )
          : const Align(
              alignment: AlignmentDirectional.centerStart,
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            ),
    );
  }
}

/// El marco de una tarjeta de Ajustes: su título y lo que lleve dentro.
class SettingsFrame extends StatelessWidget {
  const SettingsFrame({required this.child, this.title, super.key});

  final String? title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    // Con su propio material: lo que lleve tinta al tocarlo se pinta sobre él.
    return Material(
      color: AppColors.white,
      borderRadius: const BorderRadius.all(Radius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null) ...[
              Text(title, style: Theme.of(context).textTheme.labelSmall),
              const SizedBox(height: 10),
            ],
            child,
          ],
        ),
      ),
    );
  }
}
