import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/port/client_mode_gateway.dart';

// Puerto del modo clienta. Quién lo implementa se decide en la raíz de composición
// (lib/app/composition.dart), y los tests ponen su doble.

final clientModeGatewayProvider = Provider<ClientModeGateway>(
  (ref) =>
      throw UnimplementedError('clientModeGatewayProvider sin implementación'),
);
