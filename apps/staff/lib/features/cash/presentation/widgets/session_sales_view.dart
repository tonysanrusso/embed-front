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
import '../../domain/model/sale_origin.dart';
import '../../domain/model/sold_sale.dart';
import 'cash_failure_text.dart';
import '../../../../core/ui/ticket_text.dart';

/// Las ventas cobradas en la caja abierta, de la más reciente a la más antigua, también
/// las anuladas. Tocar una la abre como quedó.
class SessionSalesView extends ConsumerWidget {
  const SessionSalesView({
    required this.sessionId,
    required this.walkInLabel,
    required this.onOpen,
    required this.onClose,
    super.key,
  });

  final String sessionId;

  /// Cómo se llama a una clienta de paso, que no tiene nombre.
  final String walkInLabel;

  /// Abre esa venta. [about] es de quién es, para la barra de su pantalla.
  final void Function(SoldSale sale, String about) onOpen;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final loading = ref.watch(sessionSalesProvider(sessionId));
    final sales = loading.value;
    return Material(
      color: AppColors.stone,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FlowTopBar(
            icon: Icons.arrow_back,
            tooltip: l10n.cashBack,
            onPressed: onClose,
            title: l10n.cashSales,
          ),
          Expanded(
            child: sales == null
                ? Center(
                    child: loading.hasError
                        ? Text(
                            cashFailureText(
                              l10n,
                              loading.error,
                              fallback: l10n.salesLoadError,
                            ),
                            style: text.bodyLarge,
                          )
                        : const CircularProgressIndicator(),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(40, 32, 40, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          sales.isEmpty
                              ? l10n.salesNone
                              : l10n.salesCount(sales.length),
                          style: sales.isEmpty
                              ? text.bodyLarge
                              : text.labelSmall,
                        ),
                        const SizedBox(height: 12),
                        for (final sale in sales)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _SaleRow(
                              sale: sale,
                              who: _who(l10n, sale),
                              onTap: () => onOpen(sale, _about(l10n, sale)),
                            ),
                          ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  /// De quién es: su nombre o, sin ficha, que es una clienta de paso.
  String _who(AppLocalizations l10n, SoldSale sale) =>
      sale.clientName ?? walkInLabel;

  /// Lo que dice la barra al abrirla: de quién es y su ticket, para no confundirla con
  /// otra de la misma clienta.
  String _about(AppLocalizations l10n, SoldSale sale) =>
      '${_who(l10n, sale)} · ${l10n.salesTicket(ticketText(sale.number))}';
}

/// Una venta de la lista, con lo que la distingue de otra de la misma clienta: qué se
/// vendió y de qué cita, y su ticket, cómo se pagó y quién la cobró.
class _SaleRow extends StatelessWidget {
  const _SaleRow({required this.sale, required this.who, required this.onTap});

  final SoldSale sale;
  final String who;
  final VoidCallback onTap;

  /// Cuántas cosas vendidas se nombran antes de decir «y N más».
  static const _namedItems = 2;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    const radius = BorderRadius.all(Radius.circular(16));
    // Una anulada se apaga entera: sigue ahí para consultarla, pero ya no cuenta.
    final muted = sale.voided ? AppColors.inkMuted : null;
    return Material(
      color: AppColors.white,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 72,
                child: Text(
                  clockText(sale.soldAt.hour * 60 + sale.soldAt.minute),
                  style: text.headlineMedium?.copyWith(
                    fontSize: 19,
                    color: muted,
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            who,
                            style: text.titleMedium?.copyWith(color: muted),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (sale.voided) ...[
                          const SizedBox(width: 10),
                          StatusTag(
                            l10n.salesVoided,
                            tone: StatusTone.critical,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _what(l10n, locale),
                      style: text.bodyMedium?.copyWith(
                        color: AppColors.inkSoft,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      [
                        l10n.salesTicket(ticketText(sale.number)),
                        if (sale.paymentMethods.isNotEmpty)
                          sale.paymentMethods.join(' + '),
                        l10n.salesSoldBy(sale.soldByName),
                      ].join(' · '),
                      style: text.bodySmall?.copyWith(
                        color: AppColors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Text(
                moneyText(sale.total, sale.currency),
                style: text.headlineMedium?.copyWith(
                  fontSize: 20,
                  color: muted,
                  decoration: sale.voided ? TextDecoration.lineThrough : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Qué se vendió y de qué cita: «Nkj · cita de las 18:15», «Adelanto de la cita del
  /// 28 nov a las 10:00», «Venta rápida · Serum». Si la cita es del día del cobro, basta
  /// la hora.
  String _what(AppLocalizations l10n, String locale) {
    final items = _items(l10n);
    final at = sale.appointmentAt;
    if (at == null) {
      return [l10n.cashQuickSale, if (items.isNotEmpty) items].join(' · ');
    }
    final sameDay =
        at.year == sale.soldAt.year &&
        at.month == sale.soldAt.month &&
        at.day == sale.soldAt.day;
    final time = clockText(at.hour * 60 + at.minute);
    final day = DateFormat.MMMd(locale).format(at);
    if (sale.kind == SaleKind.deposit) {
      return sameDay
          ? l10n.salesForDepositAt(time)
          : l10n.salesForDepositDay(day, time);
    }
    final appointment = sale.walkIn
        ? l10n.salesForWalkIn(time)
        : sameDay
        ? l10n.salesForAppointmentAt(time)
        : l10n.salesForAppointmentDay(day, time);
    return [if (items.isNotEmpty) items, appointment].join(' · ');
  }

  /// Lo vendido, nombrando las primeras cosas: «Corte, Tinte y 2 más».
  String _items(AppLocalizations l10n) {
    final items = sale.items;
    if (items.length <= _namedItems) {
      return items.join(', ');
    }
    return l10n.salesMoreItems(
      items.take(_namedItems).join(', '),
      items.length - _namedItems,
    );
  }
}
