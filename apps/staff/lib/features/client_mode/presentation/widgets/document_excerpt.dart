import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../l10n/app_localizations.dart';

/// El principio de un texto del centro, para no llenarle la pantalla. Si no cabe entero,
/// lo dice y deja abrirlo; si cabe, no hay nada más que leer y no ofrece nada.
///
/// Se enseña de corrido: los párrafos del documento se ven al abrirlo.
class DocumentExcerpt extends StatelessWidget {
  const DocumentExcerpt({
    required this.text,
    required this.maxLines,
    required this.onRead,
    super.key,
  });

  final String text;

  static final _breaks = RegExp(r'\s*\n\s*');

  /// Cuántas líneas se enseñan sin abrirlo.
  final int maxLines;

  /// Quiere leerlo entero.
  final VoidCallback onRead;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final style = Theme.of(context).textTheme.bodyLarge
        ?.copyWith(fontSize: 16, height: 1.5);
    // Un salto de párrafo dejaría una línea en blanco donde debería seguir el texto.
    final running = text.trim().replaceAll(_breaks, ' ');
    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: running, style: style),
          maxLines: maxLines,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: constraints.maxWidth);
        final cut = painter.didExceedMaxLines;
        painter.dispose();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              running,
              maxLines: maxLines,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
            if (cut)
              TextButton(
                onPressed: onRead,
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 48),
                  foregroundColor: AppColors.accent,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                ),
                child: Text(
                  l10n.clientReadWhole,
                  style: const TextStyle(fontSize: 17),
                ),
              ),
          ],
        );
      },
    );
  }
}
