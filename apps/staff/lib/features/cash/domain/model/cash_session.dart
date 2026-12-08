/// Lo cobrado con un método de pago en una sesión de caja, ya restadas las devoluciones.
class MethodTotal {
  const MethodTotal({required this.name, required this.net, this.fee = 0});

  final String name;
  final double net;

  /// La comisión estimada que el proveedor del método se queda de eso: la de cada cobro,
  /// con la que el centro tenía puesta al hacerlo, menos la de lo devuelto por él.
  final double fee;

  /// Lo que le llega al centro, descontada la comisión.
  double get received => net - fee;
}

/// De dónde sale el efectivo que debería haber en el cajón, además del fondo: lo dice el
/// servidor, partida a partida, para que quien cierra y no cuadra vea por qué.
class CashBreakdown {
  const CashBreakdown({
    required this.charged,
    required this.refunded,
    required this.movedIn,
    required this.movedOut,
  });

  /// Lo cobrado en efectivo.
  final double charged;

  /// Lo devuelto en efectivo.
  final double refunded;

  /// Las entradas que no son ventas.
  final double movedIn;

  /// Las salidas que no son devoluciones.
  final double movedOut;
}

/// La caja abierta: lo que debería haber en el cajón ahora y lo cobrado por cada método.
class CashSession {
  const CashSession({
    required this.id,
    required this.currency,
    required this.openedAt,
    required this.openedToday,
    required this.openingFloat,
    required this.expectedCash,
    required this.breakdown,
    required this.byMethod,
  });

  final String id;

  /// La moneda del centro, por su código.
  final String currency;

  /// Cuándo se abrió, en la hora de la sede.
  final DateTime openedAt;

  /// Se abrió hoy. Si viene de otro día, sin cerrar, hay que decir de cuál.
  final bool openedToday;

  /// El efectivo con el que se abrió.
  final double openingFloat;

  /// El efectivo que debería haber: el fondo, lo cobrado en efectivo y las entradas, menos
  /// las salidas y lo devuelto.
  final double expectedCash;

  /// Las partidas de las que sale [expectedCash], sin contar el fondo.
  final CashBreakdown breakdown;
  final List<MethodTotal> byMethod;
}

/// Cómo ha quedado una caja al cerrarla: lo que debía haber, lo contado y la diferencia.
class CashClosing {
  const CashClosing({
    required this.currency,
    required this.expectedCash,
    required this.countedCash,
  });

  final String currency;
  final double expectedCash;
  final double countedCash;

  /// Lo que sobra (positivo) o falta (negativo) respecto a lo esperado.
  double get difference => countedCash - expectedCash;
}
