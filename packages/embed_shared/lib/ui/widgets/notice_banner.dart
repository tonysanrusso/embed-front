import 'package:material_ui/material_ui.dart';

import '../app_colors.dart';

/// Aviso en línea, dentro de la pantalla. `blocking` es para lo que impide seguir.
class NoticeBanner extends StatelessWidget {
  const NoticeBanner({required this.text, this.blocking = true, super.key});

  final String text;
  final bool blocking;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: blocking ? AppColors.dangerSoft : AppColors.warningSoft,
          borderRadius: const BorderRadius.all(Radius.circular(12)),
        ),
        child: Text(
          text,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
            color: blocking ? AppColors.danger : AppColors.warning,
          ),
        ),
      ),
    );
  }
}
