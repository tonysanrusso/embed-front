import 'package:embed_shared/ui/pickers/date_picker.dart';
import 'package:embed_shared/ui/pickers/material_date_picker.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:embed_shared/api/no_retry.dart';

import '../core/api/panel_client.dart';
import '../core/config/panel_config.dart';
import '../features/access/application/access_ports.dart';
import '../features/access/data/keycloak_identity_provider.dart';
import '../features/access/data/session_api_gateway.dart';
import '../features/centers/application/centers_ports.dart';
import '../features/centers/data/center_api_gateway.dart';
import '../features/centers/data/centers_api_gateway.dart';
import '../features/offering/application/offering_ports.dart';
import '../features/offering/data/base_catalogs_api_gateway.dart';
import '../features/offering/data/base_texts_api_gateway.dart';
import '../features/offering/data/center_types_api_gateway.dart';
import '../features/offering/data/client_terms_api_gateway.dart';
import '../features/platform/application/platform_ports.dart';
import '../features/platform/data/app_versions_api_gateway.dart';
import '../features/platform/data/panel_team_api_gateway.dart';
import 'app.dart';

/// Raíz de composición: el único sitio que sabe qué implementa cada puerto.
Widget composePanel(PanelConfig config) {
  final client = PanelClient(baseUrl: config.apiBaseUrl);
  return ProviderScope(
    retry: noRetry,
    overrides: [
      identityProviderProvider.overrideWithValue(
        KeycloakIdentityProvider(
          issuer: config.identityIssuer,
          clientId: config.identityClientId,
        ),
      ),
      sessionGatewayProvider.overrideWithValue(SessionApiGateway(client)),
      centersGatewayProvider.overrideWithValue(CentersApiGateway(client)),
      centerGatewayProvider.overrideWithValue(CenterApiGateway(client)),
      centerTypesGatewayProvider.overrideWithValue(
        CenterTypesApiGateway(client),
      ),
      clientTermsGatewayProvider.overrideWithValue(
        ClientTermsApiGateway(client),
      ),
      baseCatalogsGatewayProvider.overrideWithValue(
        BaseCatalogsApiGateway(client),
      ),
      baseTextsGatewayProvider.overrideWithValue(BaseTextsApiGateway(client)),
      appVersionsGatewayProvider.overrideWithValue(
        AppVersionsApiGateway(client),
      ),
      panelTeamGatewayProvider.overrideWithValue(PanelTeamApiGateway(client)),
      datePickerProvider.overrideWithValue(pickDateWithMaterial),
    ],
    child: const PanelApp(),
  );
}
