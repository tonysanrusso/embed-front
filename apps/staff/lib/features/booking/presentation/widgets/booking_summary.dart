import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/clock_text.dart';
import '../../../../core/ui/money_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/draft_state.dart';
import '../../domain/model/booking_series.dart';
import '../booking_messages.dart';
import 'client_clash_notice.dart';
import 'repeat_picker.dart';

/// Resumen de la cita que se va a reservar: cuándo, qué se hace y con quién, qué cuesta,
/// si pide adelanto, y el botón que la reserva. Con quién se dice siempre, también cuando
/// no se ha preguntado porque solo una persona hace el servicio.
///
/// Lo que la cita es —su hora, sus servicios y su total— va junto, en una pieza oscura que
/// se lee como un resguardo; lo que se le puede añadir (la nota, repetirla) queda debajo.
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
    // Los precios son los de la última respuesta, que puede ser de la cita de antes de
    // un cambio que aún se está consultando.
    final priced = offer != null && offer.quotes.length == state.lines.length;

    return Container(
      width: 380,
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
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
                _Ticket(
                  label: l10n.bookingSummary,
                  day: dayText,
                  // La hora, grande: es lo que se le dice a quien reserva.
                  hero: slot == null
                      ? null
                      : now
                      ? l10n.walkInNow
                      : clockText(slot.startMinute),
                  span: slot == null
                      ? null
                      : '${l10n.timeRange(clockText(slot.startMinute), clockText(slot.endMinute))}'
                            ' · ${durationText(l10n, slot.endMinute - slot.startMinute)}',
                  lines: [
                    if (priced)
                      for (final (index, line) in state.lines.indexed)
                        (
                          name: line.service.name,
                          who: l10n.bookingWith(line.professional.fullName),
                          price: moneyText(
                            offer.quotes[index].price,
                            offer.currency,
                          ),
                        ),
                  ],
                  totalLabel: l10n.total,
                  total: priced ? moneyText(offer.total, offer.currency) : null,
                ),
                if (priced) ...[
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(l10n.bookingPriceNote, style: text.bodySmall),
                  ),
                  // Quien llega sin cita ya está aquí: no hay hueco que guardar con un
                  // adelanto.
                  if (offer.asksDeposit && !walkIn) ...[
                    const SizedBox(height: 14),
                    NoticeBanner(
                      text: l10n.bookingDeposit(
                        moneyText(offer.deposit, offer.currency),
                        offer.depositHoldHours,
                      ),
                      blocking: false,
                    ),
                  ],
                  const SizedBox(height: 18),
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

/// La cita, como un resguardo: su día, su hora en grande, lo que se le hace y con quién, y
/// lo que cuesta. Es lo único oscuro de la pantalla: lo que se va a reservar se ve antes
/// que nada.
class _Ticket extends StatelessWidget {
  const _Ticket({
    required this.label,
    required this.day,
    required this.hero,
    required this.span,
    required this.lines,
    required this.totalLabel,
    required this.total,
  });

  final String label;
  final String day;

  /// La hora a la que empieza, o «Ahora»; `null` mientras no se ha elegido.
  final String? hero;

  /// De qué hora a qué hora y cuánto dura; `null` mientras no hay hora.
  final String? span;
  final List<({String name, String who, String price})> lines;
  final String totalLabel;

  /// Lo que cuesta todo; `null` mientras no se sabe.
  final String? total;

  static const _rule = Divider(height: 1, color: AppColors.graphiteRaised);

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final hero = this.hero;
    final span = this.span;
    final total = this.total;
    final muted = text.bodyMedium?.copyWith(color: AppColors.onGraphiteMuted);
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
      decoration: const BoxDecoration(
        color: AppColors.graphite,
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            label,
            style: text.labelSmall?.copyWith(color: AppColors.onGraphiteFaint),
          ),
          const SizedBox(height: 10),
          // Sin hora todavía, el día es lo que se sabe: va él en grande.
          if (hero == null)
            Text(
              day,
              style: text.headlineMedium?.copyWith(
                fontSize: 24,
                color: AppColors.white,
              ),
            )
          else ...[
            Text(day, style: muted),
            const SizedBox(height: 2),
            Text(
              hero,
              style: text.headlineMedium?.copyWith(
                fontSize: 44,
                height: 1.1,
                color: AppColors.white,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
          if (span != null) ...[
            const SizedBox(height: 2),
            Text(span, style: muted),
          ],
          if (lines.isNotEmpty) ...[
            const SizedBox(height: 18),
            _rule,
            for (final line in lines) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            line.name,
                            style: text.bodyMedium?.copyWith(
                              color: AppColors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            line.who,
                            style: text.bodySmall?.copyWith(
                              color: AppColors.onGraphiteMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      line.price,
                      style: text.bodyMedium?.copyWith(
                        color: AppColors.white,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              _rule,
            ],
          ],
          if (total != null) ...[
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(child: Text(totalLabel, style: muted)),
                Text(
                  total,
                  style: text.headlineMedium?.copyWith(
                    fontSize: 28,
                    color: AppColors.white,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
