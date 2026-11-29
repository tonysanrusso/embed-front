import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/service_choices.dart';
import '../domain/model/waitlist_entry.dart';
import '../domain/port/booking_gateway.dart';

// Puerto de la reserva. Quién lo implementa se decide en la raíz de composición
// (lib/app/composition.dart), y los tests ponen su doble.

final bookingGatewayProvider = Provider<BookingGateway>(
  (ref) =>
      throw UnimplementedError('bookingGatewayProvider sin implementación'),
);

/// Quién puede hacer un servicio y en qué variantes, mientras se elige en pantalla.
final serviceChoicesProvider = FutureProvider.autoDispose
    .family<ServiceChoices, String>(
      (ref, serviceId) =>
          ref.watch(bookingGatewayProvider).serviceChoices(serviceId),
    );

/// Quienes esperan un hueco, la que lleva más tiempo primero.
final waitlistProvider = FutureProvider.autoDispose<List<WaitlistEntry>>(
  (ref) => ref.watch(bookingGatewayProvider).waitlist(),
);
