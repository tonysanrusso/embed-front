/// Un descuento: un porcentaje o un importe.
class SaleDiscount {
  const SaleDiscount.percent(this.value) : percent = true;

  const SaleDiscount.amount(this.value) : percent = false;

  /// Es un porcentaje; si no, un importe.
  final bool percent;

  /// El porcentaje, de hasta 100, o el importe.
  final double value;

  @override
  bool operator ==(Object other) =>
      other is SaleDiscount && other.percent == percent && other.value == value;

  @override
  int get hashCode => Object.hash(percent, value);
}

/// Un producto de una venta, con su cantidad.
class SaleProduct {
  const SaleProduct({
    required this.productId,
    required this.quantity,
    this.professionalId,
    this.discount,
  });

  final String productId;
  final double quantity;

  /// Quién lo vendió.
  final String? professionalId;
  final SaleDiscount? discount;
}

/// Lo que una venta abierta lleva y se puede cambiar. El servidor lo sustituye entero con
/// cada cambio, así que siempre viaja completo: lo que no vaya deja de estar. Los
/// servicios no van aquí: salen de la cita.
class SaleContent {
  const SaleContent({
    required this.products,
    required this.serviceDiscounts,
    required this.discount,
    required this.credit,
    required this.notes,
  });

  final List<SaleProduct> products;

  /// El descuento de cada servicio de la cita que lo tiene, por su línea.
  final Map<String, SaleDiscount> serviceDiscounts;

  /// El descuento sobre el total.
  final SaleDiscount? discount;

  /// El saldo a favor de la clienta que se usa; cero si no usa.
  final double credit;
  final String? notes;

  /// Lo mismo, usando ese importe del saldo a favor.
  SaleContent withCredit(double credit) => SaleContent(
    products: products,
    serviceDiscounts: serviceDiscounts,
    discount: discount,
    credit: credit,
    notes: notes,
  );

  /// Lo mismo, apuntando quién vendió ese producto, o nadie en concreto con `null`. No
  /// cambia ningún importe: el saldo a favor se queda como está.
  SaleContent withSeller(String productId, String? professionalId) =>
      SaleContent(
        products: [
          for (final product in products)
            product.productId != productId
                ? product
                : SaleProduct(
                    productId: productId,
                    quantity: product.quantity,
                    professionalId: professionalId,
                    discount: product.discount,
                  ),
        ],
        serviceDiscounts: serviceDiscounts,
        discount: discount,
        credit: credit,
        notes: notes,
      );

  /// Lo mismo, con esa cantidad de ese producto: lo añade si no estaba y lo quita si la
  /// cantidad es cero. El saldo a favor se suelta: cuánto cabe depende del total que salga.
  /// Uno nuevo nace vendido por [seller], si se sabe quién.
  SaleContent withProduct(String productId, double quantity, {String? seller}) {
    final had = products.any((product) => product.productId == productId);
    return SaleContent(
      products: [
        for (final product in products)
          if (product.productId != productId)
            product
          else if (quantity > 0)
            SaleProduct(
              productId: productId,
              quantity: quantity,
              professionalId: product.professionalId,
              discount: product.discount,
            ),
        if (!had && quantity > 0)
          SaleProduct(
            productId: productId,
            quantity: quantity,
            professionalId: seller,
          ),
      ],
      serviceDiscounts: serviceDiscounts,
      discount: discount,
      credit: 0,
      notes: notes,
    );
  }

  /// Lo mismo, con ese descuento en ese servicio de la cita, o sin él. El saldo a favor
  /// se suelta: cuánto cabe depende del total que salga.
  SaleContent withServiceDiscount(String lineId, SaleDiscount? discount) =>
      SaleContent(
        products: products,
        serviceDiscounts: {
          for (final MapEntry(key: other, value: kept)
              in serviceDiscounts.entries)
            if (other != lineId) other: kept,
          lineId: ?discount,
        },
        discount: this.discount,
        credit: 0,
        notes: notes,
      );

  /// Lo mismo, con ese descuento sobre el total, o sin ninguno. El saldo a favor se
  /// suelta: cuánto cabe depende del total que salga.
  SaleContent withDiscount(SaleDiscount? discount) => SaleContent(
    products: products,
    serviceDiscounts: serviceDiscounts,
    discount: discount,
    credit: 0,
    notes: notes,
  );
}
