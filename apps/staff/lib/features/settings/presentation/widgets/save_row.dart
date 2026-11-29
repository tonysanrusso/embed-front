import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../core/ui/unsaved_changes.dart';
import '../../../../l10n/app_localizations.dart';

/// El pie de un formulario de Ajustes: el botón de guardar y, recién guardado, que lo está.
class SaveRow extends StatelessWidget {
  const SaveRow({
    required this.saved,
    required this.changed,
    required this.onSave,
    super.key,
  });

  /// Se acaba de guardar y nada ha cambiado desde entonces.
  final bool saved;

  /// Hay cambios sin guardar, valgan o no: Ajustes pregunta antes de dejarlos atrás.
  final bool changed;

  /// `null` mientras no haya nada que guardar, o no valga, o se esté guardando.
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return UnsavedMark(
      changed: changed,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (saved)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text(
                l10n.settingsSaved,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: AppColors.success),
              ),
            ),
          FilledButton(onPressed: onSave, child: Text(l10n.settingsSave)),
        ],
      ),
    );
  }
}
