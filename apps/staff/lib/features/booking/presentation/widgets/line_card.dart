import 'package:embed_shared/ui/app_colors.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/widgets/initials_avatar.dart';
import '../../../../l10n/app_localizations.dart';

/// Un servicio de una cita, al reservarla o al cambiarla: qué es, con quién, cuánto cuesta
/// y cómo cambiarlo o quitarlo. Quien lo hace va delante, con sus iniciales: es lo que se
/// busca al repasar una cita de varios servicios.
class LineCard extends StatelessWidget {
  const LineCard({
    required this.name,
    required this.professional,
    required this.detail,
    required this.price,
    required this.removeTooltip,
    required this.onChange,
    required this.onRemove,
    super.key,
  });

  /// El servicio, con su variante si la tiene.
  final String name;

  /// Quien lo hace.
  final String professional;

  /// Con quién y, si ya se sabe, a qué hora.
  final String detail;

  /// Lo que cuesta, ya escrito; `null` mientras no se sabe.
  final String? price;

  /// Cómo se anuncia el botón de quitarlo: «Quitar Manicure».
  final String removeTooltip;

  /// `null` si no se puede cambiar.
  final VoidCallback? onChange;

  /// `null` si no se puede quitar: es el único que le queda a la cita.
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final price = this.price;
    return Material(
      color: AppColors.white,
      borderRadius: const BorderRadius.all(Radius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 14, 6, 14),
        child: Row(
          children: [
            InitialsAvatar(name: professional, size: 44),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: text.titleMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    detail,
                    style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (price != null) ...[
              const SizedBox(width: 16),
              Text(
                price,
                style: text.titleMedium?.copyWith(
                  fontSize: 18,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
            const SizedBox(width: 8),
            // Lo que se hace con él, discreto: lo que pesa es el servicio.
            TextButton(onPressed: onChange, child: Text(l10n.bookingChange)),
            IconButton(
              onPressed: onRemove,
              tooltip: removeTooltip,
              color: AppColors.inkMuted,
              icon: const Icon(Icons.close, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}
