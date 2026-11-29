import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import 'client_buttons.dart';
import 'document_card.dart';

/// Algo que la clienta ha abierto para leerlo entero antes de aceptarlo o firmarlo.
///
/// Ocupa el sitio de la pantalla en la que estaba y no es una ventana aparte: desaparece
/// con el modo clienta, sin dejar nada suyo encima de la pantalla de bloqueo.
class ClientReader extends StatelessWidget {
  const ClientReader({
    required this.title,
    required this.onClose,
    required this.child,
    this.action,
    this.onAction,
    super.key,
  });

  final String title;

  /// Ha terminado de leer: vuelve a donde estaba, con lo que tenía respondido.
  final VoidCallback onClose;

  /// Lo otro que puede hacer con lo que lee, ya escrito; `null` si solo se lee.
  final String? action;
  final VoidCallback? onAction;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final action = this.action;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: DocumentCard(title: title, child: child),
        ),
        const SizedBox(width: 32),
        SizedBox(
          width: 320,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              FilledButton(
                onPressed: onClose,
                style: ClientButtons.primary,
                child: Text(l10n.clientReadBack, style: ClientButtons.label),
              ),
              if (action != null) ...[
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: onAction,
                  style: ClientButtons.secondary,
                  child: Text(action, style: ClientButtons.secondaryLabel),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
