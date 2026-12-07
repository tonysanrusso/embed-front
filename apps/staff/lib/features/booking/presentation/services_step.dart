import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/client_words.dart';

import '../../../core/ui/clock_text.dart';
import '../../../core/ui/money_text.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';

import '../../../l10n/app_localizations.dart';
import '../application/draft_controller.dart';
import '../application/draft_state.dart';
import '../domain/model/booking_line.dart';
import '../domain/model/booking_slot.dart';
import '../domain/model/client_summary.dart';
import 'booking_messages.dart';
import 'widgets/no_slots_text.dart';
import 'widgets/booking_summary.dart';
import '../../../core/ui/widgets/flow_top_bar.dart';
import 'widgets/series_result.dart';
import 'widgets/line_card.dart';
import 'widgets/service_picker.dart';
import 'widgets/slot_chip.dart';
import 'widgets/slot_day_bar.dart';
import 'widgets/slot_gone_panel.dart';
import 'widgets/waitlist_offer.dart';

/// Segundo paso de la reserva: qué se va a hacer, con quién y a qué hora. A la derecha,
/// el resumen de lo que se va a reservar.
class ServicesStep extends ConsumerStatefulWidget {
  const ServicesStep({
    required this.client,
    required this.day,
    required this.firstDay,
    required this.onBack,
    required this.onBooked,
    required this.onWaitlisted,
    this.waitlistEntryId,
    required this.walkIn,
    this.preferredProfessionalId,
    this.preferredMinute,
    required this.initialLines,
    required this.initialNotes,
    this.onBookLater,
    super.key,
  });

  /// Los servicios y la nota con los que empieza: los de una atención sin cita que pasa a
  /// ser una cita para más tarde.
  final List<BookingLine> initialLines;
  final String initialNotes;

  /// En una atención sin cita que ahora no cabe: darle cita para más tarde, hoy u otro
  /// día, con lo mismo. `null` si no se ofrece.
  final void Function(List<BookingLine> lines, String notes)? onBookLater;

  /// Con quién se quiere la cita y a qué hora, si se abrió desde un rato libre de la
  /// agenda. Quien haga el servicio queda ya puesta, y la hora, elegida si la cita cabe.
  final String? preferredProfessionalId;
  final int? preferredMinute;

  /// Para quién es; `null` si es alguien de paso, que solo puede ser al atender sin cita.
  final ClientSummary? client;

  /// Es una atención sin cita: es para hoy, y si cabe ahora, ya queda elegido.
  final bool walkIn;

  /// La clienta ha quedado apuntada en la lista de espera, sin cita.
  final VoidCallback onWaitlisted;

  /// La entrada de la lista de espera para la que se reserva; `null` si la cita no viene
  /// de la lista.
  final String? waitlistEntryId;

  /// El día en el que se abre la cita.
  final DateTime day;

  /// El primer día en el que se puede reservar: hoy en la sede.
  final DateTime firstDay;
  final VoidCallback onBack;
  final VoidCallback onBooked;

  @override
  ConsumerState<ServicesStep> createState() => _ServicesStepState();
}

class _ServicesStepState extends ConsumerState<ServicesStep> {
  // Cuántas horas cercanas se proponen cuando la elegida se ha ocupado.
  static const _nearestCount = 4;

  late final DraftKey _key = (
    clientId: widget.client?.id,
    day: widget.day,
    walkIn: widget.walkIn,
    wantedMinute: widget.preferredMinute,
  );
  late final _notes = TextEditingController(text: widget.initialNotes);

  /// El panel de elegir servicio está abierto.
  bool _picking = false;

  /// El servicio que se está cambiando; `null` si el panel añade uno nuevo.
  int? _replacing;

  @override
  void initState() {
    super.initState();
    if (widget.initialLines.isNotEmpty) {
      // Al construir no se puede cambiar el borrador: en cuanto se ha pintado.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ref
              .read(draftControllerProvider(_key).notifier)
              .startWith(widget.initialLines);
        }
      });
    }
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  void _openPicker({int? replacing}) => setState(() {
    _picking = true;
    _replacing = replacing;
  });

  void _closePicker() => setState(() => _picking = false);

  void _picked(BookingLine line) {
    final controller = ref.read(draftControllerProvider(_key).notifier);
    final replacing = _replacing;
    if (replacing == null) {
      controller.addLine(line);
    } else {
      controller.replaceLine(replacing, line);
    }
    _closePicker();
  }

  void _book() => ref
      .read(draftControllerProvider(_key).notifier)
      .book(notes: _notes.text, waitlistEntryId: widget.waitlistEntryId);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final state = ref.watch(draftControllerProvider(_key));
    final controller = ref.read(draftControllerProvider(_key).notifier);
    final catalog = state.catalog;
    final replacing = _replacing;
    final client = widget.client;
    final series = state.series;

    ref.listen(draftControllerProvider(_key), (previous, next) {
      if (next.booked && !(previous?.booked ?? false)) {
        widget.onBooked();
      }
      if (next.waitlisted && !(previous?.waitlisted ?? false)) {
        widget.onWaitlisted();
      }
    });

    return Stack(
      children: [
        Column(
          children: [
            FlowTopBar(
              icon: Icons.chevron_left,
              tooltip: l10n.bookingBack(ClientWords.of(context).the),
              onPressed: widget.onBack,
              title: widget.walkIn ? l10n.walkInTitle : l10n.bookingTitle,
              about: client == null
                  ? l10n.walkInAnonymous
                  : '${client.fullName} · ${client.phone}',
            ),
            if (series != null)
              // Reservada la serie, lo que queda es ver cómo ha salido.
              Expanded(
                child: SeriesResult(series: series, onDone: widget.onBooked),
              )
            else
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: _content(l10n, state, controller)),
                    BookingSummary(
                      state: state,
                      dayText: DateFormat.MMMMEEEEd(locale).format(state.day),
                      notes: _notes,
                      onBook: _book,
                      walkIn: widget.walkIn,
                      onRepeat: controller.repeat,
                    ),
                  ],
                ),
              ),
          ],
        ),
        if (_picking && catalog != null)
          Positioned.fill(
            child: ServicePicker(
              catalog: catalog,
              anonymous: client == null,
              initial: replacing == null ? null : state.lines[replacing],
              preferred: catalog.professionals
                  .where((one) => one.id == widget.preferredProfessionalId)
                  .firstOrNull,
              onPicked: _picked,
              onClose: _closePicker,
            ),
          ),
      ],
    );
  }

  Widget _content(
    AppLocalizations l10n,
    DraftState state,
    DraftController controller,
  ) {
    final text = Theme.of(context).textTheme;
    final failure = state.failure;
    if (state.catalog == null) {
      return failure == null
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    bookingFailureText(l10n, failure),
                    style: text.bodyLarge,
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: controller.retry,
                    child: Text(l10n.retry),
                  ),
                ],
              ),
            );
    }

    final offer = state.offer;
    final slot = state.slot;
    return ListView(
      padding: const EdgeInsets.fromLTRB(40, 32, 40, 32),
      children: [
        Text(
          widget.walkIn ? l10n.walkInStepServices : l10n.bookingStepServices,
          style: text.labelSmall,
        ),
        const SizedBox(height: 14),
        for (final (index, line) in state.lines.indexed) ...[
          LineCard(
            name: switch (line.variant) {
              null => line.service.name,
              final variant => '${line.service.name} · ${variant.name}',
            },
            professional: line.professional.fullName,
            detail: _lineDetail(l10n, state, index),
            price: offer != null && offer.quotes.length == state.lines.length
                ? moneyText(offer.quotes[index].price, offer.currency)
                : moneyText(line.service.basePrice, line.service.currency),
            removeTooltip: l10n.bookingRemove(line.service.name),
            onChange: () => _openPicker(replacing: index),
            onRemove: () => controller.removeLine(index),
          ),
          const SizedBox(height: 10),
        ],
        if (state.lines.isEmpty)
          // Sin servicios todavía, lo primero es elegir uno: se dice y se ofrece ahí.
          _FirstService(
            hint: l10n.bookingNoServices,
            action: l10n.bookingAddService,
            onAdd: () => _openPicker(),
          )
        else ...[
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => _openPicker(),
              style: TextButton.styleFrom(foregroundColor: AppColors.accent),
              icon: const Icon(Icons.add, size: 20),
              label: Text(l10n.bookingAddAnother),
            ),
          ),
          const SizedBox(height: 18),
          // Cuándo: el día y sus horas, en una pieza.
          Material(
            color: AppColors.white,
            borderRadius: const BorderRadius.all(Radius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 14, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.walkIn)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(l10n.walkInToday, style: text.labelSmall),
                    )
                  else
                    SlotDayBar(
                      day: state.day,
                      canGoBack: state.day.isAfter(widget.firstDay),
                      onShow: controller.showDay,
                    ),
                  const SizedBox(height: 14),
                  // La hora que se tocó en la agenda no ha salido: se dice, para que
                  // no se busque.
                  if (state.wantedMissed) ...[
                    NoticeBanner(
                      text: l10n.bookingWantedMissed(
                        clockText(state.wantedMinute!),
                      ),
                      blocking: false,
                    ),
                    const SizedBox(height: 14),
                  ],
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: _slots(l10n, text, state, controller, slot),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _slots(
    AppLocalizations l10n,
    TextTheme text,
    DraftState state,
    DraftController controller,
    BookingSlot? slot,
  ) {
    final offer = state.offer;
    final goneMinute = state.goneMinute;
    if (state.failure != null && !state.searching) {
      return Align(
        alignment: Alignment.centerLeft,
        child: OutlinedButton(
          onPressed: controller.retry,
          child: Text(l10n.retry),
        ),
      );
    }
    if (offer == null || (state.searching && goneMinute == null)) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (goneMinute != null) {
      return SlotGonePanel(
        body: l10n.bookingGoneBody,
        actionLabel: l10n.bookingBookHere,
        nearest: offer.nearestTo(goneMinute, count: _nearestCount),
        busy: state.searching || state.submitting,
        onBook: (nearest) {
          controller.pickSlot(nearest);
          _book();
        },
        onShowAll: controller.showAllSlots,
      );
    }
    if (offer.slots.isEmpty && widget.walkIn) {
      // Quien ya está aquí no se apunta a la lista de espera: se le da cita para más tarde.
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NoticeBanner(
            text: l10n.walkInNoSlots(offer.walkInMaxWaitMinutes),
            blocking: false,
          ),
          ..._bookLater(l10n, state),
        ],
      );
    }
    if (offer.slots.isEmpty) {
      final first = state.lines.first;
      final others = [
        for (final line in state.lines.skip(1)) line.service.name,
      ];
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NoticeBanner(text: noSlotsText(l10n, offer), blocking: false),
          // Quien ya viene de la lista de espera sigue en ella: no se le vuelve a ofrecer.
          // Y nadie espera hueco un día en que el centro no abre.
          if (widget.waitlistEntryId == null && offer.closed == null) ...[
            const SizedBox(height: 14),
            WaitlistOffer(
              // Otro día es otra propuesta: empieza de nuevo en él.
              key: ValueKey(state.day),
              day: state.day,
              firstDay: widget.firstDay,
              about: l10n.waitlistAbout(
                first.service.name,
                first.professional.fullName,
              ),
              busy: state.submitting,
              // La espera es para un servicio: los demás de la cita van en la nota.
              onAdd: (from, to) => controller.waitlist(
                from: from,
                to: to,
                notes: [
                  if (others.isNotEmpty) l10n.waitlistAlso(others.join(', ')),
                  if (_notes.text.trim().isNotEmpty) _notes.text.trim(),
                ].join(' · '),
              ),
            ),
          ],
        ],
      );
    }
    final chips = Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final (index, option) in offer.slots.indexed)
          SlotChip(
            key: ValueKey(option.startMinute),
            minute: option.startMinute,
            label: offer.startsNow && index == 0
                ? l10n.walkInNowAt(clockText(option.startMinute))
                : null,
            selected: option.startMinute == slot?.startMinute,
            onTap: () => controller.pickSlot(option),
          ),
      ],
    );
    if (!widget.walkIn || offer.startsNow) {
      return chips;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NoticeBanner(
          text: l10n.walkInNotNow(offer.walkInMaxWaitMinutes),
          blocking: false,
        ),
        const SizedBox(height: 14),
        chips,
        ..._bookLater(l10n, state),
      ],
    );
  }

  /// Ahora no cabe: se le da cita para más tarde, hoy u otro día. Se pasa a «Nueva cita»
  /// con lo mismo, sin volver a elegirlo. Una cita pide ficha: sin ella se dice.
  List<Widget> _bookLater(AppLocalizations l10n, DraftState state) {
    final onBookLater = widget.onBookLater;
    if (onBookLater == null) {
      return const [];
    }
    if (widget.client == null) {
      return [
        const SizedBox(height: 14),
        Text(
          l10n.walkInBookLaterNeedsRecord,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ];
    }
    return [
      const SizedBox(height: 18),
      Align(
        alignment: Alignment.centerLeft,
        child: OutlinedButton(
          onPressed: state.submitting
              ? null
              : () => onBookLater(state.lines, _notes.text),
          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 52)),
          child: Text(l10n.walkInBookLater),
        ),
      ),
    ];
  }

  /// Con quién es el servicio y, cuando ya hay hora elegida, de qué hora a qué hora y en
  /// qué espacio.
  String _lineDetail(AppLocalizations l10n, DraftState state, int index) {
    final line = state.lines[index];
    final slot = state.slot;
    final offer = state.offer;
    if (slot != null && index < slot.lines.length) {
      final at = l10n.bookingLineAt(
        line.professional.fullName,
        clockText(slot.lines[index].startMinute),
        clockText(slot.lines[index].endMinute),
      );
      final room = slot.lines[index].roomName;
      return room == null ? at : '$at · $room';
    }
    final minutes = offer != null && offer.quotes.length == state.lines.length
        ? offer.quotes[index].durationMinutes
        : line.service.durationMinutes;
    return minutes == null
        ? line.professional.fullName
        : '${line.professional.fullName} · ${durationText(l10n, minutes)}';
  }
}

/// La cita antes de tener ningún servicio: qué toca, y el botón que lo hace.
class _FirstService extends StatelessWidget {
  const _FirstService({
    required this.hint,
    required this.action,
    required this.onAdd,
  });

  final String hint;
  final String action;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Material(
      color: AppColors.white,
      borderRadius: const BorderRadius.all(Radius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 40, 32, 40),
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: AppColors.accentSoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.spa_outlined,
                size: 30,
                color: AppColors.accent,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              hint,
              textAlign: TextAlign.center,
              style: text.bodyLarge?.copyWith(color: AppColors.inkSoft),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add, size: 20),
              label: Text(action),
            ),
          ],
        ),
      ),
    );
  }
}
