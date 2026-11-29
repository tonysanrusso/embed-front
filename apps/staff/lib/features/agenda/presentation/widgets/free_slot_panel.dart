import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../core/ui/clock_text.dart';
import '../../../../l10n/app_localizations.dart';

/// Lo que se puede hacer con un rato libre de la agenda de alguien: reservar una cita
/// ahí, que es lo más frecuente, o bloquearlo.
class FreeSlotPanel extends StatelessWidget {
  const FreeSlotPanel({
    required this.professionalName,
    required this.dayText,
    required this.minute,
    required this.onBook,
    required this.onBlock,
    required this.onClose,
    super.key,
  });

  final String professionalName;

  /// El día que se ve, ya escrito.
  final String dayText;

  /// La hora tocada, en minutos desde la medianoche de la sede.
  final int minute;

  /// Abre «Nueva cita» con esa hora y esa profesional ya puestas.
  final VoidCallback onBook;

  /// Pasa a bloquear ese rato.
  final VoidCallback onBlock;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: onClose,
            child: const ColoredBox(color: Color(0x33000000)),
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Material(
            color: AppColors.white,
            child: SizedBox(
              width: 440,
              height: double.infinity,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(28, 28, 28, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            l10n.freeSlotTitle(clockText(minute)),
                            style: text.headlineMedium,
                          ),
                        ),
                        IconButton(
                          onPressed: onClose,
                          tooltip: l10n.blockClose,
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$professionalName · $dayText',
                      style: text.bodyMedium?.copyWith(
                        color: AppColors.inkMuted,
                      ),
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: onBook,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 56),
                      ),
                      child: Text(l10n.freeSlotBook),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: onBlock,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 52),
                      ),
                      child: Text(l10n.freeSlotBlock),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
