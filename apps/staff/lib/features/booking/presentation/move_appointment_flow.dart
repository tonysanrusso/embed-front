import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../core/ui/clock_text.dart';
import '../../../core/ui/money_text.dart';

import 'package:embed_shared/ui/widgets/notice_banner.dart';

import '../../../l10n/app_localizations.dart';
import '../application/move_controller.dart';
import '../application/move_state.dart';
import '../domain/model/appointment_to_move.dart';
import '../domain/model/booking_catalog.dart';
import '../domain/model/booking_line.dart';
import '../domain/model/move_line.dart';
import 'booking_messages.dart';
import '../../../core/ui/widgets/flow_top_bar.dart';
import 'widgets/no_slots_text.dart';
import 'widgets/client_clash_notice.dart';
import 'widgets/line_card.dart';
import 'widgets/service_picker.dart';
import 'widgets/slot_chip.dart';
import 'widgets/slot_day_bar.dart';
import 'widgets/slot_gone_panel.dart';

/// «Cambiar la cita»: una cita ya reservada se lleva a otra hora u otro día, o se le
/// cambian los servicios o quién los hace. Ocupa toda la pantalla, por encima de la agenda.
///
/// Un servicio que sigue igual conserva el precio con el que se reservó; el que cambia o se
/// añade toma el de hoy. El total que se enseña es el que queda: lo calcula el servidor.
class MoveAppointmentFlow extends ConsumerStatefulWidget {
  const MoveAppointmentFlow({
    required this.appointment,
    required this.today,
    required this.walkInLabel,
    required this.onClose,
    required this.onMoved,
    super.key,
  });

  /// La cita que se cambia, tal como está ahora.
  final AppointmentToMove appointment;

  /// Hoy en la sede. No se lleva a antes.
  final DateTime today;

  /// Cómo se nombra a quien no tiene ficha: «Clienta de paso».
  final String walkInLabel;

  /// Se sale sin cambiar nada.
  final VoidCallback onClose;

  /// La cita ya está cambiada: el día y la hora en los que ha quedado.
  final void Function(DateTime day, int startMinute) onMoved;

  @override
  ConsumerState<MoveAppointmentFlow> createState() =>
      _MoveAppointmentFlowState();
}

class _MoveAppointmentFlowState extends ConsumerState<MoveAppointmentFlow> {
  // Cuántas horas cercanas se proponen cuando la elegida se ha ocupado.
  static const _nearestCount = 4;

  /// El panel de elegir servicio está abierto.
  bool _picking = false;

  /// El servicio que se está cambiando; `null` si el panel añade uno nuevo.
  int? _replacing;

  AppointmentToMove get _appointment => widget.appointment;

  void _picked(BookingLine picked) {
    final controller = ref.read(moveControllerProvider(_appointment).notifier);
    final variant = picked.variant;
    final line = MoveLine(
      serviceId: picked.service.id,
      variantId: variant?.id,
      serviceName: variant == null
          ? picked.service.name
          : '${picked.service.name} · ${variant.name}',
      professionalId: picked.professional.id,
      professionalName: picked.professional.fullName,
    );
    final replacing = _replacing;
    if (replacing == null) {
      controller.addLine(line);
    } else {
      controller.replaceLine(replacing, line);
    }
    setState(() => _picking = false);
  }

  /// El servicio que se cambia, como lo conoce el panel, para abrirlo ya en él. `null` si
  /// el centro ya no lo ofrece o quien lo hacía ya no está: entonces se elige de cero.
  static BookingLine? _initial(BookingCatalog catalog, MoveLine line) {
    final service = catalog.services
        .where((one) => one.id == line.serviceId)
        .firstOrNull;
    final professional = catalog.professionals
        .where((one) => one.id == line.professionalId)
        .firstOrNull;
    return service == null || professional == null
        ? null
        : BookingLine(service: service, professional: professional);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final appointment = _appointment;
    final state = ref.watch(moveControllerProvider(appointment));
    final controller = ref.read(moveControllerProvider(appointment).notifier);
    final slot = state.slot;
    final failure = state.failure;
    final offer = state.offer;
    final catalog = state.catalog;
    final replacing = _replacing;
    final busy = state.submitting;
    // El precio de cada servicio lo da el servidor con las horas; mientras las busca para
    // otros servicios, el que hay ya no corresponde.
    final priced =
        offer != null &&
        !state.searching &&
        offer.quotes.length == state.lines.length;

    ref.listen(moveControllerProvider(appointment), (previous, next) {
      final slot = next.slot;
      if (next.moved && !(previous?.moved ?? false) && slot != null) {
        widget.onMoved(next.day, slot.startMinute);
      }
    });

    return ColoredBox(
      color: AppColors.stone,
      child: Stack(
        children: [
          Column(
            children: [
              FlowTopBar(
                icon: Icons.close,
                tooltip: l10n.moveClose,
                onPressed: widget.onClose,
                title: l10n.moveTitle,
                about: appointment.clientName ?? widget.walkInLabel,
              ),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(40, 32, 40, 32),
                        children: [
                          Text(l10n.moveStep, style: text.labelSmall),
                          const SizedBox(height: 6),
                          Text(
                            l10n.moveNow(
                              DateFormat.MMMEd(locale).format(appointment.day),
                              clockText(appointment.startMinute),
                              clockText(appointment.endMinute),
                            ),
                            style: text.bodyLarge,
                          ),
                          const SizedBox(height: 16),
                          for (final (index, line) in state.lines.indexed) ...[
                            LineCard(
                              name: line.serviceName,
                              professional: line.professionalName,
                              detail: line.professionalName,
                              price: priced
                                  ? moneyText(
                                      offer.quotes[index].price,
                                      offer.currency,
                                    )
                                  : null,
                              removeTooltip: l10n.bookingRemove(
                                line.serviceName,
                              ),
                              // Sin el catálogo no hay de dónde elegir otro.
                              onChange: catalog == null || busy
                                  ? null
                                  : () => setState(() {
                                      _picking = true;
                                      _replacing = index;
                                    }),
                              // A la cita le queda siempre al menos un servicio.
                              onRemove: state.lines.length < 2 || busy
                                  ? null
                                  : () => controller.removeLine(index),
                            ),
                            const SizedBox(height: 10),
                          ],
                          Align(
                            alignment: Alignment.centerLeft,
                            child: OutlinedButton.icon(
                              onPressed: catalog == null || busy
                                  ? null
                                  : () => setState(() {
                                      _picking = true;
                                      _replacing = null;
                                    }),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 52),
                              ),
                              icon: const Icon(Icons.add, size: 20),
                              label: Text(l10n.bookingAddAnother),
                            ),
                          ),
                          const SizedBox(height: 28),
                          SlotDayBar(
                            day: state.day,
                            canGoBack: state.day.isAfter(widget.today),
                            onShow: controller.showDay,
                          ),
                          const SizedBox(height: 14),
                          _slots(l10n, state, controller),
                        ],
                      ),
                    ),
                    Container(
                      width: 380,
                      padding: const EdgeInsets.fromLTRB(28, 32, 28, 28),
                      decoration: const BoxDecoration(
                        color: AppColors.white,
                        border: Border(left: BorderSide(color: AppColors.mist)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(l10n.moveNewTime, style: text.labelSmall),
                          const SizedBox(height: 14),
                          Text(
                            DateFormat.MMMMEEEEd(locale).format(state.day),
                            style: text.headlineMedium?.copyWith(fontSize: 24),
                          ),
                          if (slot != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              l10n.timeRange(
                                clockText(slot.startMinute),
                                clockText(slot.endMinute),
                              ),
                              style: text.bodyLarge,
                            ),
                            // Dónde será: al cambiar de hora puede cambiar el espacio.
                            if (slot.rooms.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                slot.rooms.join(' · '),
                                style: text.bodyMedium,
                              ),
                            ],
                          ],
                          if (priced) ...[
                            const SizedBox(height: 18),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Expanded(
                                  child: Text(
                                    l10n.moveTotal,
                                    style: text.bodyLarge,
                                  ),
                                ),
                                Text(
                                  moneyText(offer.total, offer.currency),
                                  style: text.headlineMedium?.copyWith(
                                    fontSize: 24,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                          if (state.day != appointment.day) ...[
                            const SizedBox(height: 16),
                            NoticeBanner(
                              text: l10n.moveOtherDayWarning,
                              blocking: false,
                            ),
                          ],
                          const Spacer(),
                          if (offer != null && slot != null)
                            ClientClashNotice(
                              offer: offer,
                              slot: slot,
                              catalog: catalog,
                            ),
                          if (failure != null) ...[
                            NoticeBanner(
                              text: bookingFailureText(l10n, failure),
                            ),
                            const SizedBox(height: 12),
                          ],
                          if (!controller.canMove && !state.submitting) ...[
                            Text(
                              slot == null
                                  ? l10n.movePickSlot
                                  : l10n.moveCurrentSlot,
                              style: text.bodySmall,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 10),
                          ],
                          FilledButton(
                            onPressed: controller.canMove
                                ? controller.move
                                : null,
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 64),
                            ),
                            child: Text(l10n.moveSubmit),
                          ),
                        ],
                      ),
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
                // Una cita sin clienta solo admite los servicios que no piden ficha.
                anonymous: appointment.clientName == null,
                initial: replacing == null
                    ? null
                    : _initial(catalog, state.lines[replacing]),
                onPicked: _picked,
                onClose: () => setState(() => _picking = false),
              ),
            ),
        ],
      ),
    );
  }

  Widget _slots(
    AppLocalizations l10n,
    MoveState state,
    MoveController controller,
  ) {
    final offer = state.offer;
    final goneMinute = state.goneMinute;
    if (state.failure != null && !state.searching && offer == null) {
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
        body: l10n.moveGoneBody,
        actionLabel: l10n.moveHere,
        // La hora que ya tiene solo es una propuesta si lo que cambia es otra cosa.
        nearest: offer
            .nearestTo(goneMinute, count: _nearestCount + 1)
            .where(
              (near) =>
                  controller.linesChanged ||
                  !_appointment.isAt(state.day, near.startMinute),
            )
            .take(_nearestCount)
            .toList(),
        busy: state.searching || state.submitting,
        onBook: (nearest) {
          controller.pickSlot(nearest);
          controller.move();
        },
        onShowAll: controller.showAllSlots,
      );
    }
    if (offer.slots.isEmpty) {
      return NoticeBanner(text: noSlotsText(l10n, offer), blocking: false);
    }
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final option in offer.slots)
          SlotChip(
            key: ValueKey(option.startMinute),
            minute: option.startMinute,
            selected: option.startMinute == state.slot?.startMinute,
            onTap: () => controller.pickSlot(option),
          ),
      ],
    );
  }
}
