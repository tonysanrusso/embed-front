import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../l10n/app_localizations.dart';

/// Una pregunta dentro del panel de la cita, antes de hacer algo que conviene pensar: qué
/// se va a hacer, lo que implica, el botón que lo hace y cómo volver atrás.
class PanelPrompt extends StatelessWidget {
  const PanelPrompt({
    required this.title,
    required this.children,
    required this.confirmLabel,
    required this.onConfirm,
    required this.onBack,
    this.irreversible = true,
    super.key,
  });

  final String title;

  /// Lo que implica y lo que haya que rellenar o marcar antes de confirmar.
  final List<Widget> children;
  final String confirmLabel;

  /// `null` mientras falta algo por rellenar o hay una acción en marcha.
  final VoidCallback? onConfirm;

  /// `null` mientras hay una acción en marcha.
  final VoidCallback? onBack;

  /// No tiene vuelta atrás: el botón se pinta en rojo. Si la tiene, con el acento.
  final bool irreversible;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: text.titleMedium),
        const SizedBox(height: 4),
        ...children,
        const SizedBox(height: 14),
        FilledButton(
          onPressed: onConfirm,
          style: FilledButton.styleFrom(
            backgroundColor: irreversible ? AppColors.danger : null,
            minimumSize: const Size(0, 60),
          ),
          child: Text(confirmLabel),
        ),
        const SizedBox(height: 6),
        TextButton(onPressed: onBack, child: Text(l10n.detailBack)),
      ],
    );
  }
}
