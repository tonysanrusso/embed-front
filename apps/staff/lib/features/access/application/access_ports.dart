import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/port/access_gateway.dart';
import '../domain/port/device_token_store.dart';
import '../domain/port/identity_provider.dart';
import '../domain/port/installed_app.dart';

// Puertos del acceso. Aquí solo se declaran: quién los implementa se decide en la raíz de
// composición (lib/app/composition.dart), y los tests ponen sus dobles.

final accessGatewayProvider = Provider<AccessGateway>(
  (ref) => throw UnimplementedError('accessGatewayProvider sin implementación'),
);

final identityProviderProvider = Provider<IdentityProvider>(
  (ref) =>
      throw UnimplementedError('identityProviderProvider sin implementación'),
);

final installedAppProvider = Provider<InstalledApp>(
  (ref) => throw UnimplementedError('installedAppProvider sin implementación'),
);

final deviceTokenStoreProvider = Provider<DeviceTokenStore>(
  (ref) =>
      throw UnimplementedError('deviceTokenStoreProvider sin implementación'),
);
