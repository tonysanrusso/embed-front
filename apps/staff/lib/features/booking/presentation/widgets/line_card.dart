import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../l10n/app_localizations.dart';

/// Un servicio de una cita, al reservarla o al cambiarla: qué es, con quién, cuánto cuesta
/// y cómo cambiarlo o quitarlo.
class LineCard extends StatelessWidget {
  const LineCard({
    required this.name,
    required this.detail,
    required this.price,
    required this.removeTooltip,
    required this.onChange,
    required this.onRemove,
    super.key,
  });

  /// El servicio, con su variante si la tiene.
  final String name;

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
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 8, 14),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: text.titleMedium),
                const SizedBox(height: 3),
                Text(detail, style: text.bodyMedium),
              ],
            ),
          ),
          if (price != null) ...[
            const SizedBox(width: 16),
            Text(
              price,
              style: text.headlineMedium?.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w500,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
          const SizedBox(width: 16),
          OutlinedButton(
            onPressed: onChange,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 48),
              padding: const EdgeInsets.symmetric(horizontal: 18),
              side: const BorderSide(color: AppColors.line),
            ),
            child: Text(l10n.bookingChange),
          ),
          IconButton(
            onPressed: onRemove,
            tooltip: removeTooltip,
            icon: const Icon(Icons.close),
          ),
        ],
      ),
    );
  }
}
