import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';

import '../../../../core/ui/money_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/model/product.dart';
import '../../domain/model/sale.dart';
import '../../../../core/ui/amount_text.dart';
import '../../domain/model/sale_content.dart';
import '../../domain/model/sale_extras.dart';

import 'package:embed_shared/ui/widgets/option_button.dart';

import 'sale_discount_card.dart';

/// Lo que se cobra: sus líneas, por lo que valían, los productos que se pueden añadir y
/// cómo se llega a lo que queda por pagar. Todos los importes son del servidor.
class SaleDetail extends StatefulWidget {
  const SaleDetail({
    required this.sale,
    required this.refunded,
    required this.products,
    required this.sellers,
    required this.onProduct,
    required this.onSeller,
    required this.onServiceDiscount,
    super.key,
  });

  final Sale sale;

  /// Las líneas que ya se devolvieron.
  final Set<String> refunded;

  /// Los productos que el centro vende; vacío mientras no se saben.
  final List<Product> products;

  /// Quiénes pueden haber vendido un producto; vacío mientras no se saben.
  final List<Named> sellers;

  /// Deja esa cantidad de ese producto en la venta; cero lo quita. `null` mientras no se
  /// puede tocar, o si la venta ya está cobrada.
  final void Function(String productId, double quantity)? onProduct;

  /// Apunta quién vendió ese producto, o nadie en concreto con `null`. `null` mientras no
  /// se puede tocar, o si la venta ya está cobrada.
  final void Function(String productId, String? professionalId)? onSeller;

  /// Pone ese descuento en ese servicio de la cita, o se lo quita con `null`. `null`
  /// mientras no se puede tocar, o si la venta no admite descuentos.
  final void Function(String appointmentLineId, SaleDiscount? discount)?
  onServiceDiscount;

  @override
  State<SaleDetail> createState() => _SaleDetailState();
}

class _SaleDetailState extends State<SaleDetail> {
  /// Se están eligiendo productos. Una venta que nace vacía, la rápida, no tiene otra
  /// cosa que hacer: abre ya con la lista.
  late bool _picking = widget.sale.lines.isEmpty;

  /// Lo que se busca entre ellos, cuando son muchos.
  final _productSearch = TextEditingController();

  @override
  void dispose() {
    _productSearch.dispose();
    super.dispose();
  }

  /// El servicio de la cita al que se le está escribiendo un descuento.
  String? _discounting;

  /// El producto del que se está eligiendo quién lo vendió.
  String? _choosingSeller;

  /// Cuánto hay ya de ese producto en la venta.
  double _quantityOf(String productId) => widget.sale.lines
      .where((line) => line.productId == productId)
      .fold<double>(0, (sum, line) => sum + line.quantity);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final sale = widget.sale;
    final shownProducts = productsMatching(
      widget.products,
      _productSearch.text,
    );
    final onProduct = widget.onProduct;
    final sellers = widget.sellers;
    final onSeller = widget.onSeller;
    final onServiceDiscount = widget.onServiceDiscount;
    String money(double amount) => moneyText(amount, sale.currency);
    final discount = sale.discount;
    final totals = [
      if (sale.discountTotal > 0)
        (
          discount != null && discount.percent
              ? l10n.saleDiscountRowPercent(numberText(discount.value))
              : l10n.saleDiscount,
          '− ${money(sale.discountTotal)}',
        ),
      (l10n.saleTaxBase, money(sale.taxBase)),
      (l10n.saleTax, money(sale.taxAmount)),
      (l10n.saleTotal, money(sale.total)),
      if (sale.depositApplied > 0)
        (l10n.saleDeposit, '− ${money(sale.depositApplied)}'),
      if (sale.creditApplied > 0)
        (l10n.saleCredit, '− ${money(sale.creditApplied)}'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.saleLines, style: text.labelSmall),
        const SizedBox(height: 12),
        if (sale.lines.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              l10n.saleEmpty,
              style: text.bodyLarge?.copyWith(color: AppColors.inkMuted),
            ),
          ),
        for (final line in sale.lines)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _Card(
              padding: line.productId == null
                  ? const EdgeInsets.fromLTRB(20, 16, 20, 16)
                  : const EdgeInsets.fromLTRB(20, 8, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(line.description, style: text.titleMedium),
                            // De un producto se dice quién lo vendió, y se puede cambiar
                            // mientras la venta sigue abierta.
                            if (line.productId case final productId?
                                when sellers.isNotEmpty)
                              _Seller(
                                name: sellers
                                    .where(
                                      (seller) =>
                                          seller.id == line.professionalId,
                                    )
                                    .firstOrNull
                                    ?.name,
                                onChange: sale.open && onSeller != null
                                    ? () => setState(
                                        () => _choosingSeller =
                                            _choosingSeller == productId
                                            ? null
                                            : productId,
                                      )
                                    : null,
                              ),
                            // Su descuento propio; el del total va abajo, con los totales.
                            if (line.ownDiscount > 0)
                              Text(
                                l10n.saleDiscountOfAmount(
                                  money(line.ownDiscount),
                                ),
                                style: text.bodyMedium,
                              ),
                            // Lo ya devuelto sigue en la venta, marcado.
                            if (widget.refunded.contains(line.id)) ...[
                              const SizedBox(height: 4),
                              StatusTag(
                                l10n.saleRefunded,
                                tone: StatusTone.inactive,
                              ),
                            ],
                          ],
                        ),
                      ),
                      // A un servicio de la cita se le pone un descuento solo para él, o
                      // se le quita el que tiene.
                      if (line.appointmentLineId case final lineId?
                          when sale.open &&
                              onServiceDiscount != null &&
                              _discounting != lineId)
                        TextButton(
                          onPressed: line.ownDiscount > 0
                              ? () => onServiceDiscount(lineId, null)
                              : () => setState(() => _discounting = lineId),
                          child: Text(
                            line.ownDiscount > 0
                                ? l10n.saleDiscountRemove
                                : l10n.saleLineDiscountAdd,
                          ),
                        ),
                      // De un producto se cambia la cantidad; a cero, se quita.
                      if (line.productId case final productId?
                          when sale.open) ...[
                        _StepButton(
                          icon: Icons.remove,
                          tooltip: l10n.saleProductLess,
                          onPressed: onProduct == null
                              ? null
                              : () => onProduct(productId, line.quantity - 1),
                        ),
                        SizedBox(
                          width: 36,
                          child: Text(
                            numberText(line.quantity),
                            textAlign: TextAlign.center,
                            style: text.titleMedium,
                          ),
                        ),
                        _StepButton(
                          icon: Icons.add,
                          tooltip: l10n.saleProductMore,
                          onPressed: onProduct == null
                              ? null
                              : () => onProduct(productId, line.quantity + 1),
                        ),
                      ],
                      SizedBox(
                        width: 112,
                        child: Text(
                          money(line.gross),
                          textAlign: TextAlign.end,
                          style: widget.refunded.contains(line.id)
                              ? text.titleMedium?.copyWith(
                                  color: AppColors.inkMuted,
                                  decoration: TextDecoration.lineThrough,
                                )
                              : text.titleMedium,
                        ),
                      ),
                    ],
                  ),
                  if (line.productId case final productId?
                      when _choosingSeller == productId &&
                          sale.open &&
                          onSeller != null) ...[
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final seller in sellers)
                          OptionButton(
                            label: seller.name,
                            selected: seller.id == line.professionalId,
                            pill: true,
                            onTap: () {
                              onSeller(productId, seller.id);
                              setState(() => _choosingSeller = null);
                            },
                          ),
                        OptionButton(
                          label: l10n.saleSellerNobody,
                          selected: line.professionalId == null,
                          pill: true,
                          onTap: () {
                            onSeller(productId, null);
                            setState(() => _choosingSeller = null);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                  if (line.appointmentLineId case final lineId?
                      when _discounting == lineId && sale.open) ...[
                    const SizedBox(height: 10),
                    DiscountForm(
                      // No se descuenta más de lo que vale el servicio.
                      maxAmount: line.gross,
                      onApply: onServiceDiscount == null
                          ? null
                          : (discount) {
                              onServiceDiscount(lineId, discount);
                              setState(() => _discounting = null);
                            },
                      onCancel: () => setState(() => _discounting = null),
                    ),
                  ],
                ],
              ),
            ),
          ),
        if (sale.open && widget.products.isNotEmpty)
          if (!_picking)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: () => setState(() => _picking = true),
                child: Text(l10n.saleProductAdd),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _Card(
                padding: const EdgeInsets.fromLTRB(20, 8, 8, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.saleProducts,
                            style: text.labelSmall,
                          ),
                        ),
                        TextButton(
                          onPressed: () => setState(() {
                            _picking = false;
                            _productSearch.clear();
                          }),
                          child: Text(l10n.saleProductsClose),
                        ),
                      ],
                    ),
                    if (widget.products.length >= productSearchFrom)
                      Padding(
                        padding: const EdgeInsets.only(right: 12, bottom: 10),
                        child: TextField(
                          controller: _productSearch,
                          onChanged: (_) => setState(() {}),
                          textInputAction: TextInputAction.search,
                          decoration: InputDecoration(
                            labelText: l10n.saleProductSearch,
                            prefixIcon: const Icon(Icons.search),
                          ),
                        ),
                      ),
                    if (shownProducts.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          l10n.saleProductSearchNone,
                          style: text.bodyMedium,
                        ),
                      ),
                    for (final product in shownProducts)
                      InkWell(
                        onTap: onProduct == null
                            ? null
                            : () => onProduct(
                                product.id,
                                _quantityOf(product.id) + 1,
                              ),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 52),
                          padding: const EdgeInsets.only(right: 12),
                          decoration: const BoxDecoration(
                            border: Border(
                              top: BorderSide(color: AppColors.mist),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  product.name,
                                  style: text.bodyLarge,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                money(product.price),
                                style: text.titleMedium,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
        const SizedBox(height: 8),
        for (final (label, amount) in totals)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: text.bodyLarge?.copyWith(color: AppColors.inkSoft),
                  ),
                ),
                Text(
                  amount,
                  style: text.bodyLarge?.copyWith(color: AppColors.inkSoft),
                ),
              ],
            ),
          ),
        const SizedBox(height: 6),
        // Cobrada ya no queda nada por cobrar que enseñar.
        if (sale.open)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(child: Text(l10n.saleDue, style: text.titleMedium)),
                Text(
                  money(sale.balanceDue),
                  style: text.headlineMedium?.copyWith(fontSize: 34),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Quién vendió un producto: su nombre, o que no se ha dicho. Si se puede cambiar, se
/// toca; si no, solo se lee, y sin nombre no se dice nada.
class _Seller extends StatelessWidget {
  const _Seller({required this.name, required this.onChange});

  final String? name;

  /// Abre o cierra la elección; `null` si ya no se puede cambiar.
  final VoidCallback? onChange;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final name = this.name;
    final label = name == null ? l10n.saleSellerAsk : l10n.saleSoldBy(name);
    final onChange = this.onChange;
    if (onChange == null) {
      return name == null
          ? const SizedBox.shrink()
          : Text(
              label,
              style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
            );
    }
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton(
        onPressed: onChange,
        style: TextButton.styleFrom(
          padding: EdgeInsets.zero,
          minimumSize: const Size(0, 40),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          foregroundColor: name == null ? AppColors.accent : AppColors.inkSoft,
        ),
        child: Text(label),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.padding, required this.child});

  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: const BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.all(Radius.circular(16)),
    ),
    child: child,
  );
}

/// Un botón redondo para subir o bajar una cantidad.
class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => IconButton.outlined(
    onPressed: onPressed,
    tooltip: tooltip,
    icon: Icon(icon, size: 20),
    constraints: const BoxConstraints.tightFor(width: 44, height: 44),
  );
}
