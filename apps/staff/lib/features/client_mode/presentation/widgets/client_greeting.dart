import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

/// Lo primero que la clienta lee en un paso: el saludo, si es el primero, y qué se le pide.
class ClientGreeting extends StatelessWidget {
  const ClientGreeting({required this.greeting, required this.lead, super.key});

  /// «Hola, Camila»; `null` si ya se la ha saludado en un paso anterior.
  final String? greeting;

  /// Qué se le pide en este paso.
  final String lead;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final greeting = this.greeting;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (greeting != null) ...[
          Text(
            greeting,
            style: text.headlineLarge?.copyWith(fontSize: 46, height: 1.1),
          ),
          const SizedBox(height: 16),
        ],
        Semantics(
          header: true,
          child: Text(
            lead,
            style: text.headlineMedium?.copyWith(
              fontSize: 26,
              height: 1.3,
              color: AppColors.ink,
            ),
          ),
        ),
      ],
    );
  }
}
