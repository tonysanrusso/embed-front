import 'package:material_ui/material_ui.dart';

import '../app_colors.dart';
import 'nudge.dart';

/// Lo que está mal en un formulario y no es de un solo campo, dicho junto a lo que
/// afecta: «Tiene que acabar después de empezar.». Además de en rojo, se dice con un toque
/// de atención al aparecer, como el error de un campo.
class InlineError extends StatelessWidget {
  const InlineError(this.text, {this.small = false, this.textAlign, super.key});

  final String text;

  /// Va bajo algo pequeño: con la letra de una ayuda.
  final bool small;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Semantics(
      liveRegion: true,
      child: Nudge(
        pulse: text,
        onAppear: true,
        child: Text(
          text,
          textAlign: textAlign,
          style: (small ? theme.bodySmall : theme.bodyMedium)?.copyWith(
            color: AppColors.danger,
          ),
        ),
      ),
    );
  }
}
