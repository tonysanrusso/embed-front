import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../l10n/app_localizations.dart';

/// Un bloque de la ficha de una clienta: su título y lo suyo, o que se está cargando, o
/// que no se ha podido cargar.
class RecordBlock<T> extends StatelessWidget {
  const RecordBlock({
    required this.title,
    required this.value,
    required this.builder,
    this.trailing,
    this.tinted = false,
    super.key,
  });

  final String title;
  final AsyncValue<T> value;
  final Widget Function(T value) builder;

  /// Lo que acompaña al título, a su derecha: un estado, una fecha.
  final Widget? trailing;

  /// Va sobre el color de aviso, y no sobre blanco.
  final bool tinted;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final trailing = this.trailing;
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
      decoration: BoxDecoration(
        color: tinted ? AppColors.warningSoft : AppColors.white,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: text.labelSmall?.copyWith(
                    color: tinted ? AppColors.warning : null,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 10),
          if (value.hasValue)
            builder(value.requireValue)
          else if (value.hasError)
            Text(
              l10n.clientBlockError,
              style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
            )
          else
            const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
        ],
      ),
    );
  }
}
