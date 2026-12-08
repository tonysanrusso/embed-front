import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';

import '../../../../core/ui/clock_text.dart';
import '../../../../core/ui/money_text.dart';
import '../../../../core/ui/widgets/flow_top_bar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/cash_ports.dart';
import '../../domain/model/cash_history.dart';
import 'cash_failure_text.dart';

/// Las cajas de los últimos treinta días: a la izquierda, cada una con cómo cuadró; a la
/// derecha, lo que pasó en la elegida y el paso a sus ventas.
class CashHistoryView extends ConsumerStatefulWidget {
  const CashHistoryView({
    required this.onSales,
    required this.onClose,
    super.key,
  });

  /// Abre las ventas de esa caja.
  final ValueChanged<String> onSales;
  final VoidCallback onClose;

  @override
  ConsumerState<CashHistoryView> createState() => _CashHistoryViewState();
}

class _CashHistoryViewState extends ConsumerState<CashHistoryView> {
  /// La caja elegida; mientras no se elige, la más reciente.
  String? _chosenId;

  static String _clock(DateTime at) => clockText(at.hour * 60 + at.minute);

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _day(BuildContext context, DateTime at) =>
      DateFormat.MMMEd(Localizations.localeOf(context).toLanguageTag())
          .format(at);

  /// De cuándo a cuándo estuvo abierta. Si se cerró otro día, con sus dos fechas: solo
  /// con las horas, «de 15:33 a 14:09» no se entiende.
  String _hours(
    BuildContext context,
    AppLocalizations l10n,
    PastSession session,
  ) => switch (session.closedAt) {
    null => l10n.historySince(_clock(session.openedAt)),
    final closedAt when _sameDay(session.openedAt, closedAt) =>
      l10n.historyFromTo(_clock(session.openedAt), _clock(closedAt)),
    final closedAt => l10n.historyFromToDays(
      _day(context, session.openedAt),
      _clock(session.openedAt),
      _day(context, closedAt),
      _clock(closedAt),
    ),
  };

  /// Cómo cuadró, en pocas palabras: la etiqueta con su estado.
  StatusTag _result(AppLocalizations l10n, PastSession session) {
    final difference = session.difference;
    if (session.open || difference == null) {
      return StatusTag(l10n.statusOpen, tone: StatusTone.active);
    }
    if (difference == 0) {
      return StatusTag(l10n.historyBalanced, tone: StatusTone.positive);
    }
    return difference > 0
        ? StatusTag(
            l10n.historyOver(moneyText(difference, session.currency)),
            tone: StatusTone.attention,
          )
        : StatusTag(
            l10n.historyShort(moneyText(-difference, session.currency)),
            tone: StatusTone.critical,
          );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final loading = ref.watch(cashHistoryProvider);
    final sessions = loading.value;
    final chosen = sessions == null
        ? null
        : sessions.where((session) => session.id == _chosenId).firstOrNull ??
              sessions.firstOrNull;
    return Material(
      color: AppColors.stone,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FlowTopBar(
            icon: Icons.arrow_back,
            tooltip: l10n.cashBack,
            onPressed: widget.onClose,
            title: l10n.cashHistory,
          ),
          Expanded(
            child: sessions == null
                ? Center(
                    child: loading.hasError
                        ? Text(
                            cashFailureText(
                              l10n,
                              loading.error,
                              fallback: l10n.historyLoadError,
                            ),
                            style: text.bodyLarge,
                          )
                        : const CircularProgressIndicator(),
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(40, 32, 40, 28),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                sessions.isEmpty
                                    ? l10n.historyNone
                                    : l10n.historyPeriod,
                                style: sessions.isEmpty
                                    ? text.bodyLarge
                                    : text.labelSmall,
                              ),
                              const SizedBox(height: 12),
                              for (final session in sessions)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: _SessionRow(
                                    day: _day(context, session.openedAt),
                                    hours: _hours(context, l10n, session),
                                    result: _result(l10n, session),
                                    selected: session.id == chosen?.id,
                                    onTap: () =>
                                        setState(() => _chosenId = session.id),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      if (chosen != null)
                        Container(
                          width: 480,
                          decoration: const BoxDecoration(
                            color: AppColors.white,
                            border: Border(
                              left: BorderSide(color: AppColors.mist),
                            ),
                          ),
                          child: _detail(context, l10n, text, chosen),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _detail(
    BuildContext context,
    AppLocalizations l10n,
    TextTheme text,
    PastSession session,
  ) {
    final detail = ref.watch(sessionDetailProvider(session.id)).value;
    String money(double amount) => moneyText(amount, session.currency);
    final expected = session.expectedCash;
    final counted = session.countedCash;
    final figures = [
      (l10n.historyFloat, money(session.openingFloat)),
      if (expected != null) (l10n.historyExpected, money(expected)),
      if (counted != null) (l10n.historyCounted, money(counted)),
    ];
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    Widget line(String label, Widget value) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: muted)),
          const SizedBox(width: 16),
          value,
        ],
      ),
    );
    Widget row(String label, String value) =>
        line(label, Text(value, style: text.titleMedium));
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _day(context, session.openedAt),
            style: text.headlineMedium?.copyWith(fontSize: 22),
          ),
          const SizedBox(height: 6),
          Text(
            _hours(context, l10n, session),
            style: text.bodyMedium?.copyWith(color: AppColors.inkSoft),
          ),
          const SizedBox(height: 16),
          for (final (label, value) in figures) row(label, value),
          // Cerrada, la diferencia es su estado: cuadró, sobró o faltó.
          if (!session.open)
            line(l10n.historyDifference, _result(l10n, session)),
          if (detail != null) ...[
            if (detail.notes case final notes?) ...[
              const SizedBox(height: 4),
              Text(notes, style: text.bodyMedium),
            ],
            // Una caja en la que no se ha cobrado nada no tiene métodos que enseñar.
            if (detail.byMethod.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(l10n.historyByMethod, style: text.labelSmall),
              const SizedBox(height: 10),
            ],
            for (final method in detail.byMethod) ...[
              row(method.name, money(method.net)),
              // Lo cobrado sigue siendo lo cobrado: debajo, solo si el método tiene
              // comisión, lo que se queda el proveedor y lo que llegará al banco.
              if (method.fee != 0)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Transform.translate(
                    offset: const Offset(0, -4),
                    child: Text(
                      l10n.historyMethodFee(
                        money(method.fee),
                        money(method.received),
                      ),
                      style: muted,
                    ),
                  ),
                ),
            ],
            if (detail.movements.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(l10n.historyMovements, style: text.labelSmall),
              const SizedBox(height: 10),
              for (final movement in detail.movements)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Por qué entró o salió el dinero es lo que se busca: va
                            // delante. Debajo, cuándo y quién lo anotó, si se sabe; si la
                            // caja siguió abierta otro día, también de cuál es.
                            Text(movement.reason, style: text.bodyLarge),
                            const SizedBox(height: 2),
                            Text(
                              [
                                _sameDay(movement.at, session.openedAt)
                                    ? _clock(movement.at)
                                    : '${_day(context, movement.at)} '
                                          '${_clock(movement.at)}',
                                ?movement.recordedBy,
                              ].join(' · '),
                              style: muted,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        '${movement.incoming ? '+' : '−'} '
                        '${money(movement.amount)}',
                        style: text.titleMedium,
                      ),
                    ],
                  ),
                ),
            ],
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: detail.sales == 0
                  ? null
                  : () => widget.onSales(session.id),
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 56)),
              child: Text(l10n.historySales(detail.sales)),
            ),
          ],
        ],
      ),
    );
  }
}

/// Una caja de la lista: de qué día es, sus horas y cómo cuadró.
class _SessionRow extends StatelessWidget {
  const _SessionRow({
    required this.day,
    required this.hours,
    required this.result,
    required this.selected,
    required this.onTap,
  });

  final String day;
  final String hours;
  final StatusTag result;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    const radius = BorderRadius.all(Radius.circular(16));
    return Material(
      color: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(
          color: selected ? AppColors.accent : AppColors.white,
          width: 1.5,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(day, style: text.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      hours,
                      style: text.bodyMedium?.copyWith(
                        color: AppColors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              result,
            ],
          ),
        ),
      ),
    );
  }
}
