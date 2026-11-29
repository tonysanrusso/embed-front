/// Cómo ha ido el envío del ticket de una venta por email.
class TicketDelivery {
  const TicketDelivery({required this.recipient, required this.sent});

  /// A qué email se ha enviado.
  final String recipient;

  /// El correo ha salido. Si no, se puede reintentar.
  final bool sent;
}
