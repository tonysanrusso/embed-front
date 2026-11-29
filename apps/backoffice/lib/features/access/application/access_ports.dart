import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/port/identity_provider.dart';
import '../domain/port/session_gateway.dart';

// Puertos del acceso. Quién los implementa se decide en la raíz de composición
// (lib/app/composition.dart), y los tests ponen sus dobles.

final identityProviderProvider = Provider<IdentityProvider>(
  (ref) =>
      throw UnimplementedError('identityProviderProvider sin implementación'),
);

final sessionGatewayProvider = Provider<SessionGateway>(
  (ref) =>
      throw UnimplementedError('sessionGatewayProvider sin implementación'),
);
