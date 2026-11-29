import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../core/ui/clock_text.dart';
import '../../../../core/ui/money_text.dart';
import '../../../../core/ui/widgets/flow_top_bar.dart';

import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/cash_desk.dart';
import '../../application/cash_ports.dart';
import '../../domain/model/cash_failure.dart';
import '../../domain/model/pending_document.dart';
import 'cash_failure_text.dart';

/// Los comprobantes que el centro emite fuera y cuyo número aún no ha anotado. A la
/// izquierda, cuáles son; a la derecha, lo que hace falta para emitir el elegido y dónde
/// anotar su serie y su número.
class PendingDocumentsView extends ConsumerStatefulWidget {
  const PendingDocumentsView({required this.onClose, super.key});

  final VoidCallback onClose;

  @override
  ConsumerState<PendingDocumentsView> createState() =>
      _PendingDocumentsViewState();
}

class _PendingDocumentsViewState extends ConsumerState<PendingDocumentsView> {
  final _series = TextEditingController();
  final _number = TextEditingController();

  /// El comprobante elegido; mientras no se elige, el más antiguo.
  String? _chosenId;
  bool _busy = false;
  CashFailure? _failure;

  @override
  void dispose() {
    _series.dispose();
    _number.dispose();
    super.dispose();
  }

  void _choose(PendingDocument document) => setState(() {
    _chosenId = document.id;
    _series.clear();
    _number.clear();
    _failure = null;
  });

  Future<void> _register(PendingDocument document) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      await ref
          .read(cashDeskProvider)
          .registerNumber(
            document.id,
            series: _series.text,
            number: _number.text,
          );
      // Anotado: se pasa al siguiente que quede.
      _chosenId = null;
      _series.clear();
      _number.clear();
    } on CashFailure catch (failure) {
      _failure = failure;
    }
    if (mounted) {
      setState(() => _busy = false);
    }
  }

  String _when(BuildContext context, PendingDocument document) {
    final at = document.createdAt;
    final day = DateFormat.MMMEd(
      Localizations.localeOf(context).toLanguageTag(),
    ).format(at);
    return '$day · ${clockText(at.hour * 60 + at.minute)}';
  }

  String _buyerText(AppLocalizations l10n, PendingDocument document) {
    final buyer = document.buyer;
    if (buyer == null) {
      return l10n.saleBuyerNone;
    }
    return [
      if (buyer.name.isNotEmpty) buyer.name,
      if (buyer.identified) '${buyer.documentType} ${buyer.documentNumber}',
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final pending = ref.watch(pendingDocumentsProvider);
    final documents = pending.value;
    final chosen = documents == null
        ? null
        : documents.where((document) => document.id == _chosenId).firstOrNull ??
              documents.firstOrNull;
    return Material(
      color: AppColors.stone,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FlowTopBar(
            icon: Icons.arrow_back,
            tooltip: l10n.cashBack,
            onPressed: widget.onClose,
            title: l10n.documentsTitle,
          ),
          Expanded(
            child: documents == null
                ? Center(
                    child: pending.hasError
                        ? Text(
                            cashFailureText(
                              l10n,
                              pending.error,
                              fallback: l10n.documentsLoadError,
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
                                documents.isEmpty
                                    ? l10n.documentsNone
                                    : l10n.documentsCount(documents.length),
                                style: documents.isEmpty
                                    ? text.bodyLarge
                                    : text.labelSmall,
                              ),
                              const SizedBox(height: 12),
                              for (final document in documents)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: _DocumentRow(
                                    when: _when(context, document),
                                    type: document.typeName,
                                    buyer: _buyerText(l10n, document),
                                    total: moneyText(
                                      document.total,
                                      document.currency,
                                    ),
                                    selected: document.id == chosen?.id,
                                    onTap: _busy
                                        ? null
                                        : () => _choose(document),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      if (chosen != null)
                        Container(
                          width: 460,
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

  /// Lo que hace falta para emitir el comprobante fuera, y dónde anotar su número.
  Widget _detail(
    BuildContext context,
    AppLocalizations l10n,
    TextTheme text,
    PendingDocument document,
  ) {
    final failure = _failure;
    final buyer = document.buyer;
    final sale = ref.watch(documentSaleProvider(document.saleId)).value;
    String money(double amount) => moneyText(amount, document.currency);
    final facts = [
      if (buyer != null && buyer.identified)
        (buyer.documentType ?? '', buyer.documentNumber),
      if (buyer != null && buyer.name.isNotEmpty)
        (l10n.documentBuyerName, buyer.name),
      if (buyer != null && buyer.address.isNotEmpty)
        (l10n.documentBuyerAddress, buyer.address),
      if (buyer == null) (l10n.documentBuyerName, l10n.documentBuyerNobody),
      for (final line in sale?.lines ?? const [])
        (line.description, money(line.total)),
      (l10n.saleTotal, money(document.total)),
    ];
    final ready =
        _series.text.trim().isNotEmpty && _number.text.trim().isNotEmpty;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${document.typeName} · ${money(document.total)}',
            style: text.headlineMedium?.copyWith(fontSize: 22),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.documentChargedAt(_when(context, document)),
            style: text.bodyMedium?.copyWith(color: AppColors.inkSoft),
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: AppColors.mist),
          const SizedBox(height: 10),
          for (final (label, value) in facts)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: text.bodyMedium?.copyWith(
                        color: AppColors.inkMuted,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Flexible(
                    child: Text(
                      value,
                      textAlign: TextAlign.end,
                      style: text.titleMedium,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 2),
          const Divider(height: 1, color: AppColors.mist),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 140,
                child: TextField(
                  controller: _series,
                  onChanged: (_) => setState(() => _failure = null),
                  textCapitalization: TextCapitalization.characters,
                  maxLength: 10,
                  decoration: InputDecoration(
                    labelText: l10n.documentSeries,
                    counterText: '',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _number,
                  onChanged: (_) => setState(() => _failure = null),
                  keyboardType: TextInputType.number,
                  maxLength: 20,
                  decoration: InputDecoration(
                    labelText: l10n.documentNumber,
                    counterText: '',
                  ),
                ),
              ),
            ],
          ),
          if (failure != null) ...[
            const SizedBox(height: 14),
            NoticeBanner(
              text: cashFailureText(
                l10n,
                failure,
                fallback: l10n.documentRegisterError,
              ),
            ),
          ],
          const SizedBox(height: 18),
          FilledButton(
            onPressed: _busy || !ready ? null : () => _register(document),
            style: FilledButton.styleFrom(minimumSize: const Size(0, 60)),
            child: Text(
              _busy ? l10n.documentRegistering : l10n.documentRegister,
            ),
          ),
        ],
      ),
    );
  }
}

/// Un comprobante de la lista: cuándo se cobró, cuál es, a nombre de quién y por cuánto.
class _DocumentRow extends StatelessWidget {
  const _DocumentRow({
    required this.when,
    required this.type,
    required this.buyer,
    required this.total,
    required this.selected,
    required this.onTap,
  });

  final String when;
  final String type;
  final String buyer;
  final String total;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
              SizedBox(
                width: 150,
                child: Text(
                  when,
                  style: text.bodyMedium?.copyWith(color: AppColors.inkSoft),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(type, style: text.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      buyer,
                      style: text.bodyMedium?.copyWith(
                        color: AppColors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              StatusTag(l10n.documentUnnumbered, tone: StatusTone.attention),
              const SizedBox(width: 16),
              Text(total, style: text.titleMedium),
            ],
          ),
        ),
      ),
    );
  }
}
