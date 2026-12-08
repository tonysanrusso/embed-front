import 'cash_session.dart';

/// Una caja de un día pasado, o la que sigue abierta, sin su detalle.
class PastSession {
  const PastSession({
    required this.id,
    required this.open,
    required this.currency,
    required this.openedAt,
    required this.closedAt,
    required this.openingFloat,
    required this.expectedCash,
    required this.countedCash,
    required this.difference,
  });

  final String id;

  /// Sigue abierta.
  final bool open;
  final String currency;

  /// Cuándo se abrió y cuándo se cerró, en la hora de la sede.
  final DateTime openedAt;
  final DateTime? closedAt;

  /// El efectivo con el que se abrió.
  final double openingFloat;

  /// Con la caja cerrada: lo que debía haber en el cajón, lo que se contó y la diferencia,
  /// negativa si faltó dinero. `null` mientras sigue abierta.
  final double? expectedCash;
  final double? countedCash;
  final double? difference;
}

/// Una entrada o una salida de efectivo que no fue una venta.
class SessionMovement {
  const SessionMovement({
    required this.incoming,
    required this.amount,
    required this.reason,
    required this.at,
    this.recordedBy,
  });

  final bool incoming;
  final double amount;
  final String reason;

  /// Quién lo anotó; `null` si ya no está entre el personal.
  final String? recordedBy;

  /// Cuándo se anotó, en la hora de la sede.
  final DateTime at;
}

/// Lo que pasó en una caja: lo cobrado con cada método, sus entradas y salidas y cuántas
/// ventas tuvo.
class SessionDetail {
  const SessionDetail({
    required this.byMethod,
    required this.movements,
    required this.sales,
    required this.notes,
  });

  final List<MethodTotal> byMethod;
  final List<SessionMovement> movements;

  /// Cuántas ventas se cobraron.
  final int sales;

  /// Lo que se anotó al cerrarla.
  final String? notes;
}
