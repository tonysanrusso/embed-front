import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/port/agenda_gateway.dart';
import '../domain/port/offline_outbox.dart';
import '../domain/port/session_gateway.dart';

// Puertos de la agenda. Quién los implementa se decide en la raíz de composición
// (lib/app/composition.dart), y los tests ponen sus dobles.

/// Donde se guarda lo apuntado sin conexión.
final offlineOutboxProvider = Provider<OfflineOutbox>(
  (ref) => throw UnimplementedError('offlineOutboxProvider sin implementación'),
);

final agendaGatewayProvider = Provider<AgendaGateway>(
  (ref) => throw UnimplementedError('agendaGatewayProvider sin implementación'),
);

/// Cuántas personas atienden en el centro. Se pregunta una vez y se recuerda: de ello
/// depende por dónde empieza quien atiende y además lleva el mostrador. Quien cambia el
/// equipo lo da por caducado.
final attendingCountProvider = FutureProvider<int>(
  (ref) => ref.watch(agendaGatewayProvider).attendingCount(),
);

final sessionGatewayProvider = Provider<SessionGateway>(
  (ref) =>
      throw UnimplementedError('sessionGatewayProvider sin implementación'),
);
