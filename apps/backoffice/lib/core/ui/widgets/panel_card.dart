import 'package:embed_shared/ui/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Una tarjeta del panel: su rótulo, lo que se puede hacer con ella y su contenido.
class PanelCard extends StatelessWidget {
  const PanelCard({
    required this.title,
    required this.children,
    this.action,
    super.key,
  });

  final String title;

  /// Lo que se hace con toda la tarjeta, a la derecha del rótulo.
  final Widget? action;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: const BorderRadius.all(Radius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 14, 22, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ConstrainedBox(
              // El mismo alto con botón que sin él.
              constraints: const BoxConstraints(minHeight: 40),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ),
                  ?action,
                ],
              ),
            ),
            ...children,
          ],
        ),
      ),
    );
  }
}

/// Una línea «qué · cuánto» de una tarjeta, con lo que se puede hacer con ella a la derecha.
class FactRow extends StatelessWidget {
  const FactRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.action,
    super.key,
  });

  final String label;
  final String value;

  /// El color del valor; el de siempre si no se dice.
  final Color? valueColor;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.mist)),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              SizedBox(
                width: 170,
                child: Text(
                  label,
                  style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
                ),
              ),
              Expanded(
                child: Text(
                  value,
                  style: text.bodyLarge?.copyWith(
                    color: valueColor ?? AppColors.ink,
                  ),
                ),
              ),
              ?action,
            ],
          ),
        ),
      ),
    );
  }
}
