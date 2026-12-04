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
import 'visit_state_tag.dart';

/// Las citas de la ficha: lo que tiene por delante y sus citas anteriores, con las
/// canceladas y las faltas. Tocar una abre su detalle. Solo se lee: una cita se cambia
/// en la agenda.
class ClientVisitsBlock extends ConsumerStatefulWidget {
  const ClientVisitsBlock({
    required this.clientId,
    required this.currency,
    required this.onOpen,
    super.key,
  });

  /// Abre el detalle de esa cita.
  final ValueChanged<String> onOpen;

  /// Cuántas anteriores se enseñan de entrada; con cada «Ver más», bastantes más.
  static const firstHistory = 3;

  final String clientId;

  /// La moneda del centro.
  final String currency;

  @override
  ConsumerState<ClientVisitsBlock> createState() => _ClientVisitsBlockState();
}

class _ClientVisitsBlockState extends ConsumerState<ClientVisitsBlock> {
  static const _step = 15;

  int _historyLimit = ClientVisitsBlock.firstHistory;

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
      final state = visitStateTag(l10n, visit);
      // El importe, solo en la que está por llegar y en la que se hizo.
      final showTotal =
          visit.state == VisitState.attended ||
          (visit.state == VisitState.reserved && upcoming);
      // Tocarla abre su detalle: lo que se hizo, lo que firmó, sus fotos y su cobro.
      return InkWell(
        key: ValueKey(visit.appointmentId),
        onTap: () => widget.onOpen(visit.appointmentId),
        child: Container(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.mist)),
          ),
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
                Text(moneyText(visit.total, widget.currency), style: muted),
              ],
              if (state case (final label, final tone)) ...[
                const SizedBox(width: 12),
                StatusTag(label, tone: tone),
              ],
              const SizedBox(width: 4),
              const Icon(
                Icons.chevron_right,
                size: 20,
                color: AppColors.inkMuted,
              ),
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
          // Las veces que ha venido y la última están en el vistazo de arriba.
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
