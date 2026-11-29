import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';

import '../../../../core/ui/money_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/clients_ports.dart';
import '../../domain/model/client_visits.dart';
import 'record_block.dart';

/// Las citas de la ficha: las veces que ha venido, lo que tiene por delante y sus citas
/// anteriores, con las canceladas y las faltas. Solo se lee: una cita se cambia en la
/// agenda.
class ClientVisitsBlock extends ConsumerStatefulWidget {
  const ClientVisitsBlock({
    required this.clientId,
    required this.currency,
    super.key,
  });

  final String clientId;

  /// La moneda del centro.
  final String currency;

  @override
  ConsumerState<ClientVisitsBlock> createState() => _ClientVisitsBlockState();
}

class _ClientVisitsBlockState extends ConsumerState<ClientVisitsBlock> {
  /// Cuántas anteriores se enseñan de entrada, y cuántas más con cada «Ver más».
  static const _first = 3;
  static const _step = 15;

  int _historyLimit = _first;

  /// Lo último que se cargó: mientras llegan más, sigue a la vista.
  ClientVisits? _shown;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final loading = ref.watch(
      clientVisitsProvider((
        clientId: widget.clientId,
        historyLimit: _historyLimit,
      )),
    );
    if (loading.hasValue) {
      _shown = loading.requireValue;
    }
    final shown = _shown;
    final thisYear = DateTime.now().year;

    /// «jue 26 nov · 10:00»; con su año si no es este.
    String when(DateTime at, {required bool withTime}) {
      final day = at.year == thisYear
          ? DateFormat.MMMEd(locale).format(at)
          : DateFormat.yMMMd(locale).format(at);
      return withTime ? '$day · ${DateFormat.Hm(locale).format(at)}' : day;
    }

    Widget line(ClientVisit visit, {required bool upcoming}) {
      // Lo que no ocurrió va apagado, y se dice qué pasó.
      final gone =
          visit.state == VisitState.cancelled ||
          visit.state == VisitState.noShow ||
          visit.state == VisitState.notPerformed;
      // En qué está la cita; la reservada que aún está por llegar no la lleva.
      final (String, StatusTone)? state = switch (visit.state) {
        VisitState.awaitingDeposit => (
          l10n.clientVisitAwaitingDeposit,
          StatusTone.attention,
        ),
        VisitState.inCenter => (l10n.clientVisitInCenter, StatusTone.highlight),
        VisitState.cancelled => (l10n.clientVisitCancelled, StatusTone.inactive),
        VisitState.noShow => (l10n.clientVisitNoShow, StatusTone.critical),
        VisitState.notPerformed => (
          l10n.clientVisitNothingDone,
          StatusTone.inactive,
        ),
        // Reservada y ya pasada: nadie dijo si vino.
        VisitState.reserved when !upcoming => (
          l10n.clientVisitUnclosed,
          StatusTone.attention,
        ),
        VisitState.reserved => null,
        VisitState.attended => (l10n.stateDone, StatusTone.positive),
      };
      // El importe, solo en la que está por llegar y en la que se hizo.
      final showTotal =
          visit.state == VisitState.attended ||
          (visit.state == VisitState.reserved && upcoming);
      return DecoratedBox(
        key: ValueKey(visit.appointmentId),
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.mist)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 168,
                child: Text(
                  when(visit.startsAt, withTime: upcoming),
                  style: text.titleSmall?.copyWith(
                    color: gone ? AppColors.inkMuted : AppColors.ink,
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final service in visit.services)
                      Text(
                        l10n.clientVisitService(
                          service.performed
                              ? service.name
                              : l10n.clientVisitNotPerformed(service.name),
                          service.professionalName,
                        ),
                        style: text.bodyMedium?.copyWith(
                          color: gone || !service.performed
                              ? AppColors.inkMuted
                              : AppColors.ink,
                        ),
                      ),
                  ],
                ),
              ),
              if (showTotal) ...[
                const SizedBox(width: 12),
                Text(
                  moneyText(visit.total, widget.currency),
                  style: muted,
                ),
              ],
              if (state case (final label, final tone)) ...[
                const SizedBox(width: 12),
                StatusTag(label, tone: tone),
              ],
            ],
          ),
        ),
      );
    }

    return RecordBlock<ClientVisits>(
      title: l10n.clientVisitsTitle,
      // Con lo anterior ya a la vista, pedir más no lo quita.
      value: shown == null ? loading : AsyncData(shown),
      builder: (visits) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(switch (visits.lastCompletedOn) {
            null => l10n.clientVisitsNever,
            final last => l10n.clientVisitsCount(
              visits.completed,
              when(last, withTime: false),
            ),
          }, style: text.bodyLarge?.copyWith(color: AppColors.ink)),
          const SizedBox(height: 14),
          Text(l10n.clientVisitsUpcoming, style: text.labelSmall),
          const SizedBox(height: 6),
          if (visits.upcoming.isEmpty)
            Text(l10n.clientVisitsNoUpcoming, style: muted)
          else
            for (final visit in visits.upcoming) line(visit, upcoming: true),
          if (visits.history.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(l10n.clientVisitsHistory, style: text.labelSmall),
            const SizedBox(height: 6),
            for (final visit in visits.history) line(visit, upcoming: false),
            if (visits.hasMore)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  onPressed: loading.isLoading
                      ? null
                      : () => setState(() => _historyLimit += _step),
                  child: Text(l10n.clientVisitsMore),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
