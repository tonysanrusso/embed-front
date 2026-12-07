import 'package:embed_shared/ui/widgets/status_tag.dart';
import 'package:material_ui/material_ui.dart';

/// Una etiqueta de estado en una columna que estira lo suyo: va a su ancho, no al de la
/// tarjeta.
class LeadingTag extends StatelessWidget {
  const LeadingTag(this.label, {required this.tone, super.key});

  final String label;
  final StatusTone tone;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: StatusTag(label, tone: tone),
      ),
    );
  }
}
