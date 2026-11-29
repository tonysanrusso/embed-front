/// Qué venta es la que se cobra.
enum SaleKind {
  /// La de una cita, con sus servicios: la prepara el servidor.
  appointment,

  /// El adelanto de una cita que aún lo espera: también la prepara el servidor.
  deposit,

  /// Una venta rápida, sin cita, que ya está abierta.
  quick,
}

/// De dónde sale la venta que se enseña.
class SaleOrigin {
  /// La venta de esa cita.
  const SaleOrigin.appointment(this.id)
    : kind = SaleKind.appointment,
      sold = false;

  /// El adelanto de esa cita.
  const SaleOrigin.deposit(this.id) : kind = SaleKind.deposit, sold = false;

  /// Esa venta rápida, aún abierta.
  const SaleOrigin.quick(this.id) : kind = SaleKind.quick, sold = false;

  /// Una venta ya cobrada, de la clase que sea, que se vuelve a ver.
  const SaleOrigin.sold(this.id, this.kind) : sold = true;

  /// El identificador de la venta; en la de una cita o su adelanto aún por cobrar, el de
  /// la cita.
  final String id;
  final SaleKind kind;

  /// Es una venta que ya se cobró: se pide por su identificador y no se descarta.
  final bool sold;

  /// Se pide por el identificador de la venta, no por el de la cita.
  bool get bySaleId => sold || kind == SaleKind.quick;

  /// Es una venta rápida que aún no se ha cobrado: salir sin cobrarla la descarta.
  bool get discardable => kind == SaleKind.quick && !sold;

  /// Es el adelanto de una cita: no lleva productos, descuento ni saldo a favor.
  bool get deposit => kind == SaleKind.deposit;

  @override
  bool operator ==(Object other) =>
      other is SaleOrigin &&
      other.id == id &&
      other.kind == kind &&
      other.sold == sold;

  @override
  int get hashCode => Object.hash(id, kind, sold);
}
