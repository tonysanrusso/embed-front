import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';

import '../../../../core/ui/money_text.dart';
import '../../../../core/ui/widgets/flow_top_bar.dart';

import 'package:embed_shared/ui/widgets/notice_banner.dart';

import '../../../../core/ui/pdf/pdf_view.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/cash_desk.dart';
import '../../application/cash_ports.dart';
import '../../domain/model/cash_failure.dart';
import '../../domain/model/sale.dart';
import '../../domain/model/sale_document.dart';
import '../../domain/model/ticket_delivery.dart';
import 'cash_failure_text.dart';

/// La venta ya está cobrada: el vuelto que hay que dar, bien a la vista, y su ticket, para
/// verlo o enviarlo por email. De aquí se sale con «Listo».
class SalePaidPanel extends ConsumerStatefulWidget {
  const SalePaidPanel({
    required this.sale,
    required this.knownEmail,
    required this.onTicket,
    required this.onVoid,
    required this.onRefund,
    required this.onDone,
    super.key,
  });

  final Sale sale;

  /// El email de la ficha de la clienta, si lo tiene: llega escrito.
  final String? knownEmail;

  /// Abre el ticket.
  final VoidCallback onTicket;

  /// Pasa a anular la venta; `null` si quien mira no puede o la venta no se anula.
  final VoidCallback? onVoid;

  /// Pasa a devolver parte de la venta; `null` si no se puede.
  final VoidCallback? onRefund;
  final VoidCallback onDone;

  @override
  ConsumerState<SalePaidPanel> createState() => _SalePaidPanelState();
}

class _SalePaidPanelState extends ConsumerState<SalePaidPanel> {
  late final _email = TextEditingController(text: widget.knownEmail ?? '');
  bool _sending = false;
  TicketDelivery? _delivery;
  CashFailure? _failure;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() {
      _sending = true;
      _delivery = null;
      _failure = null;
    });
    try {
      final delivery = await ref
          .read(cashDeskProvider)
          .sendTicket(widget.sale.id, _email.text);
      _delivery = delivery;
    } on CashFailure catch (failure) {
      _failure = failure;
    }
    if (mounted) {
      setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final sale = widget.sale;
    final delivery = _delivery;
    final failure = _failure;
    final wide = OutlinedButton.styleFrom(minimumSize: const Size(0, 56));
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(28, 32, 28, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.salePaid,
            style: text.headlineMedium?.copyWith(
              fontSize: 28,
              color: AppColors.success,
            ),
          ),
          if (sale.changeGiven > 0) ...[
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: Text(
                    l10n.saleChange,
                    style: text.bodyLarge?.copyWith(color: AppColors.inkSoft),
                  ),
                ),
                Text(
                  moneyText(sale.changeGiven, sale.currency),
                  style: text.headlineMedium?.copyWith(fontSize: 34),
                ),
              ],
            ),
          ],
          for (final document in sale.documents) ...[
            const SizedBox(height: 18),
            _DocumentCard(document: document),
          ],
          const SizedBox(height: 22),
          OutlinedButton(
            onPressed: widget.onTicket,
            style: wide,
            child: Text(l10n.saleTicketView),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _email,
            onChanged: (_) => setState(() {
              _delivery = null;
              _failure = null;
            }),
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            maxLength: 200,
            decoration: InputDecoration(
              labelText: l10n.saleTicketEmail,
              counterText: '',
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: _sending ? null : _send,
            style: wide,
            child: Text(
              _sending ? l10n.saleTicketSending : l10n.saleTicketSend,
            ),
          ),
          if (delivery != null && delivery.sent) ...[
            const SizedBox(height: 12),
            Text(
              l10n.saleTicketSent(delivery.recipient),
              style: text.bodyMedium?.copyWith(
                color: AppColors.success,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          if (delivery != null && !delivery.sent) ...[
            const SizedBox(height: 12),
            NoticeBanner(text: l10n.saleTicketNotSent(delivery.recipient)),
          ],
          if (failure != null) ...[
            const SizedBox(height: 12),
            NoticeBanner(
              text: cashFailureText(
                l10n,
                failure,
                fallback: l10n.saleTicketError,
              ),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: widget.onDone,
            style: FilledButton.styleFrom(minimumSize: const Size(0, 68)),
            child: Text(l10n.cashDone),
          ),
          if (widget.onRefund case final onRefund?) ...[
            const SizedBox(height: 8),
            TextButton(onPressed: onRefund, child: Text(l10n.saleRefundAction)),
          ],
          if (widget.onVoid case final onVoid?) ...[
            const SizedBox(height: 8),
            TextButton(
              onPressed: onVoid,
              style: TextButton.styleFrom(foregroundColor: AppColors.danger),
              child: Text(l10n.saleVoidAction),
            ),
          ],
        ],
      ),
    );
  }
}

/// El comprobante que se pidió al cobrar: cuál, a nombre de quién y su número o, si aún
/// se emite fuera, que falta anotarlo.
class _DocumentCard extends StatelessWidget {
  const _DocumentCard({required this.document});

  final ChargedDocument document;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkSoft);
    final buyer = document.buyer;
    final number = document.number;
    final who = buyer == null
        ? l10n.saleBuyerNone
        : [
            if (buyer.name.isNotEmpty) buyer.name,
            if (buyer.identified)
              '${buyer.documentType} ${buyer.documentNumber}',
          ].join(' · ');
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      decoration: const BoxDecoration(
        color: AppColors.stone,
        borderRadius: BorderRadius.all(Radius.circular(14)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.saleDocument, style: text.labelSmall),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(child: Text(document.typeName, style: text.titleMedium)),
              const SizedBox(width: 10),
              if (number == null)
                StatusTag(l10n.documentUnnumbered, tone: StatusTone.attention)
              else
                Text(number, style: text.titleMedium),
            ],
          ),
          const SizedBox(height: 2),
          Text(who, style: muted),
          if (number == null) ...[
            const SizedBox(height: 8),
            Text(
              l10n.salePaidDocumentPending,
              style: text.bodySmall?.copyWith(color: AppColors.inkMuted),
            ),
          ],
        ],
      ),
    );
  }
}

/// El ticket de una venta, a pantalla completa.
class SaleTicketView extends ConsumerWidget {
  const SaleTicketView({
    required this.saleId,
    required this.onClose,
    super.key,
  });

  final String saleId;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final ticket = ref.watch(saleTicketProvider(saleId));
    final pdfView = ref.watch(pdfViewProvider);
    final bytes = ticket.value;
    return Material(
      color: AppColors.stone,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FlowTopBar(
            icon: Icons.arrow_back,
            tooltip: l10n.saleTicketBack,
            onPressed: onClose,
            title: l10n.saleTicketTitle,
          ),
          Expanded(
            child: bytes != null
                ? pdfView(bytes)
                : Center(
                    child: ticket.hasError
                        ? Text(
                            cashFailureText(
                              l10n,
                              ticket.error,
                              fallback: l10n.saleTicketLoadError,
                            ),
                            style: Theme.of(context).textTheme.bodyLarge,
                          )
                        : const CircularProgressIndicator(),
                  ),
          ),
        ],
      ),
    );
  }
}
