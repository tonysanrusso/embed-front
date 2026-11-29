import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../core/ui/clock_text.dart';
import '../../../../core/ui/money_text.dart';

import 'package:embed_shared/ui/widgets/notice_banner.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/draft_state.dart';
import '../../domain/model/booking_series.dart';
import '../booking_messages.dart';
import 'client_clash_notice.dart';
import 'repeat_picker.dart';

/// Resumen de la cita que se va a reservar: cuándo, qué se hace y con quién, qué cuesta,
/// si pide adelanto, y el botón que la reserva. Con quién se dice siempre, también cuando
/// no se ha preguntado porque solo una persona hace el servicio.
class BookingSummary extends StatelessWidget {
  const BookingSummary({
    required this.state,
    required this.dayText,
    required this.notes,
    required this.onBook,
    required this.walkIn,
    required this.onRepeat,
    super.key,
  });

  final DraftState state;

  /// Es una atención sin cita: es para hoy, no pide adelanto y no se repite.
  final bool walkIn;

  /// Cambia cómo se repite la cita.
  final ValueChanged<Repeat?> onRepeat;

  /// El día de la cita, ya escrito.
  final String dayText;
  final TextEditingController notes;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final offer = state.offer;
    final slot = state.slot;
    final failure = state.failure;
    final repeat = state.repeat;
    // La hora elegida es este mismo minuto.
    final now =
        walkIn &&
        slot != null &&
        offer != null &&
        offer.startsNow &&
        offer.slots.first.startMinute == slot.startMinute;

    return Container(
      width: 380,
      padding: const EdgeInsets.fromLTRB(28, 32, 28, 28),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(left: BorderSide(color: AppColors.mist)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                Text(l10n.bookingSummary, style: text.labelSmall),
                const SizedBox(height: 14),
                Text(
                  now ? l10n.walkInNow : dayText,
                  style: text.headlineMedium?.copyWith(fontSize: 24),
                ),
                if (slot != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    '${l10n.timeRange(clockText(slot.startMinute), clockText(slot.endMinute))}'
                    ' · ${durationText(l10n, slot.endMinute - slot.startMinute)}',
                    style: text.bodyLarge,
                  ),
                ],
                const SizedBox(height: 20),
                // Los precios son los de la última respuesta, que puede ser de la cita
                // de antes de un cambio que aún se está consultando.
                if (offer != null &&
                    offer.quotes.length == state.lines.length) ...[
                  for (final (index, line) in state.lines.indexed)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(line.service.name, style: text.bodyMedium),
                                Text(
                                  l10n.bookingWith(line.professional.fullName),
                                  style: text.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            moneyText(
                              offer.quotes[index].price,
                              offer.currency,
                            ),
                            style: text.bodyMedium?.copyWith(
                              color: AppColors.ink,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  const Divider(height: 12, color: AppColors.mist),
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Expanded(
                        child: Text(l10n.total, style: text.titleMedium),
                      ),
                      Text(
                        moneyText(offer.total, offer.currency),
                        style: text.headlineMedium?.copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(l10n.bookingPriceNote, style: text.bodySmall),
                  // Quien llega sin cita ya está aquí: no hay hueco que guardar con un
                  // adelanto.
                  if (offer.asksDeposit && !walkIn) ...[
                    const SizedBox(height: 16),
                    NoticeBanner(
                      text: l10n.bookingDeposit(
                        moneyText(offer.deposit, offer.currency),
                        offer.depositHoldHours,
                      ),
                      blocking: false,
                    ),
                  ],
                  const SizedBox(height: 16),
                  TextField(
                    controller: notes,
                    maxLength: 2000,
                    maxLines: 2,
                    minLines: 1,
                    decoration: InputDecoration(
                      labelText: l10n.bookingNotesLabel,
                      hintText: l10n.bookingNotesHint,
                      counterText: '',
                    ),
                  ),
                  if (!walkIn) ...[
                    const SizedBox(height: 10),
                    RepeatPicker(
                      repeat: repeat,
                      day: state.day,
                      onChanged: state.submitting ? null : onRepeat,
                    ),
                  ],
                ],
              ],
            ),
          ),
          if (offer != null && slot != null)
            ClientClashNotice(offer: offer, slot: slot, catalog: state.catalog),
          if (failure != null && state.catalog != null) ...[
            NoticeBanner(text: bookingFailureText(l10n, failure)),
            const SizedBox(height: 12),
          ],
          if (state.lines.isNotEmpty &&
              slot == null &&
              (offer?.slots.isNotEmpty ?? true)) ...[
            Text(
              walkIn ? l10n.walkInPickSlot : l10n.bookingPickSlot,
              style: text.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
          ],
          FilledButton(
            onPressed: state.canBook ? onBook : null,
            style: FilledButton.styleFrom(minimumSize: const Size(0, 64)),
            child: Text(
              walkIn
                  ? now || slot == null
                        ? l10n.walkInSubmitNow
                        : l10n.walkInSubmitAt(clockText(slot.startMinute))
                  : repeat == null
                  ? l10n.bookingSubmit
                  : l10n.repeatSubmit(repeat.occurrences),
            ),
          ),
        ],
      ),
    );
  }
}
