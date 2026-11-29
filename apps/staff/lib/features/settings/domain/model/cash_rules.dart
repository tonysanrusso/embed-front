/// Qué pasa con el adelanto de una cita si la clienta cancela tarde o no se presenta.
enum LateDepositPolicy {
  /// El centro se lo queda como penalidad.
  retain,

  /// Pasa a saldo a favor de la clienta.
  credit,
}

/// Las reglas de caja del centro.
class CashRules {
  const CashRules({
    required this.discountLimitPercent,
    required this.lateDeposit,
    required this.creditExpiryMonths,
  });

  /// Lo más que puede durar el saldo a favor antes de caducar, en meses.
  static const maxExpiryMonths = 120;

  /// El descuento más alto que recepción aplica sola, en porcentaje. Por encima lo aprueba
  /// una administradora con su PIN.
  final double discountLimitPercent;

  final LateDepositPolicy lateDeposit;

  /// Meses tras los que caduca el saldo a favor; `null` si no caduca.
  final int? creditExpiryMonths;

  /// Se pueden guardar así.
  bool get valid {
    final months = creditExpiryMonths;
    return discountLimitPercent >= 0 &&
        discountLimitPercent <= 100 &&
        (months == null || (months >= 1 && months <= maxExpiryMonths));
  }

  @override
  bool operator ==(Object other) =>
      other is CashRules &&
      other.discountLimitPercent == discountLimitPercent &&
      other.lateDeposit == lateDeposit &&
      other.creditExpiryMonths == creditExpiryMonths;

  @override
  int get hashCode =>
      Object.hash(discountLimitPercent, lateDeposit, creditExpiryMonths);
}
