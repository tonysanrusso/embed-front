import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

/// Barra superior de lo que se abre a pantalla completa (reservar, mover, finalizar, una
/// ficha): cómo salir, su título y, a la derecha, de qué cita se trata si es de una.
class FlowTopBar extends StatelessWidget {
  const FlowTopBar({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    required this.title,
    this.about,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final String title;
  final String? about;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final about = this.about;
    return Container(
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(bottom: BorderSide(color: AppColors.mist)),
      ),
      child: Row(
        children: [
          IconButton.outlined(
            onPressed: onPressed,
            tooltip: tooltip,
            icon: Icon(icon),
          ),
          const SizedBox(width: 16),
          Text(title, style: text.headlineMedium?.copyWith(fontSize: 22)),
          if (about != null) ...[
            const SizedBox(width: 24),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                // Una píldora del ancho de su texto, no de toda la barra.
                child: Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: const BoxDecoration(
                    color: AppColors.stone,
                    borderRadius: BorderRadius.all(Radius.circular(20)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          about,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
