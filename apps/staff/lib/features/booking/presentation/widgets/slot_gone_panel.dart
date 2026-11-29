import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../core/ui/clock_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/model/booking_slot.dart';
import '../booking_messages.dart';

/// Otra tablet ocupó la hora elegida: la cita no se ha guardado y se proponen las horas
/// más cercanas, cada una lista para reservar con un toque.
class SlotGonePanel extends StatelessWidget {
  const SlotGonePanel({
    required this.body,
    required this.actionLabel,
    required this.nearest,
    required this.busy,
    required this.onBook,
    required this.onShowAll,
    super.key,
  });

  /// Qué ha pasado con la cita: al reservar no se ha guardado; al mover, sigue donde
  /// estaba.
  final String body;

  /// Lo que hace el botón de cada hora propuesta: reservar ahí o mover ahí.
  final String actionLabel;

  /// Las horas libres más cercanas a la que se perdió, de más a menos cercana.
  final List<BookingSlot> nearest;

  /// Hay una reserva o una búsqueda en marcha.
  final bool busy;
  final ValueChanged<BookingSlot> onBook;
  final VoidCallback onShowAll;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          liveRegion: true,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: AppColors.dangerSoft,
              borderRadius: BorderRadius.all(Radius.circular(18)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.bookingGoneTitle,
                  style: text.headlineMedium?.copyWith(
                    fontSize: 22,
                    fontWeight: FontWeight.w500,
                    color: AppColors.danger,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: text.bodyLarge?.copyWith(color: AppColors.danger),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        if (nearest.isEmpty)
          Text(l10n.bookingNoSlots, style: text.bodyLarge)
        else ...[
          Text(l10n.bookingNearest, style: text.labelSmall),
          const SizedBox(height: 10),
          for (final (index, slot) in nearest.indexed) ...[
            Container(
              padding: const EdgeInsets.fromLTRB(20, 10, 12, 10),
              decoration: const BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.all(Radius.circular(18)),
                border: Border.fromBorderSide(
                  BorderSide(color: AppColors.mist),
                ),
              ),
              child: Row(
                children: [
                  Text(
                    clockText(slot.startMinute),
                    style: text.headlineMedium?.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      durationText(l10n, slot.endMinute - slot.startMinute),
                      style: text.bodyLarge,
                    ),
                  ),
                  if (index == 0)
                    FilledButton(
                      onPressed: busy ? null : () => onBook(slot),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 52),
                      ),
                      child: Text(actionLabel),
                    )
                  else
                    OutlinedButton(
                      onPressed: busy ? null : () => onBook(slot),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 52),
                      ),
                      child: Text(actionLabel),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        ],
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: onShowAll,
            child: Text(l10n.bookingAllSlots),
          ),
        ),
      ],
    );
  }
}
