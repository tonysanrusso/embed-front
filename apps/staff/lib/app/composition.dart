import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/access/application/session_state.dart';
import '../features/access/application/session_controller.dart';
import '../core/device/screen_off.dart';
import '../core/device/system_screen_off.dart';
import '../core/phone/phone_prefix.dart';
import '../core/api/api_client.dart';
import '../core/api/branch_directory.dart';
import '../core/config/app_config.dart';
import '../core/files/file_picker.dart';
import '../core/files/file_saver.dart';
import '../core/files/image_picker.dart';
import '../core/files/system_file_picker.dart';
import '../core/files/system_file_saver.dart';
import '../core/files/system_image_picker.dart';
import '../core/links/link_opener.dart';
import '../core/links/system_link_opener.dart';
// Una tablet imprime el ticket por la red del centro; la versión web, con el navegador.
import '../core/printing/network_ticket_printing.dart'
    if (dart.library.js_interop) '../core/printing/browser_ticket_printing.dart';
import '../core/printing/ticket_printing.dart';
import '../core/ui/camera/camera_capture_view.dart';
import '../core/ui/camera/photo_capture.dart';
import '../core/ui/pdf/pdf_view.dart';
import '../core/ui/pdf/pdfx_view.dart';

import 'package:embed_shared/ui/pickers/date_picker.dart';
import 'package:embed_shared/ui/pickers/material_date_picker.dart';
import 'package:embed_shared/api/no_retry.dart';

import '../core/ui/pickers/material_time_picker.dart';
import '../core/ui/pickers/time_picker.dart';
import '../features/access/application/access_ports.dart';
import '../features/access/data/access_api_gateway.dart';
import '../features/access/data/keycloak_identity_provider.dart';
import '../features/access/data/package_installed_app.dart';
import '../features/access/data/secure_device_token_store.dart';
import '../features/agenda/application/agenda_ports.dart';
import '../features/agenda/data/agenda_api_gateway.dart';
import '../features/agenda/data/secure_offline_outbox.dart';
import '../features/agenda/data/session_api_gateway.dart';
import '../features/booking/application/booking_ports.dart';
import '../features/booking/data/booking_api_gateway.dart';
import '../features/cash/application/cash_ports.dart';
import '../features/cash/data/cash_api_gateway.dart';
import '../features/client_mode/application/client_mode_ports.dart';
import '../features/client_mode/data/client_mode_api_gateway.dart';
import '../features/clients/application/clients_ports.dart';
import '../features/clients/data/clients_api_gateway.dart';
import '../features/reminders/application/reminders_ports.dart';
import '../features/reminders/data/reminders_api_gateway.dart';
import '../features/settings/application/settings_ports.dart';
import '../features/settings/data/business_api_gateway.dart';
import '../features/settings/data/cash_settings_api_gateway.dart';
import '../features/settings/data/catalog_api_gateway.dart';
import '../features/settings/data/center_rules_api_gateway.dart';
import '../features/settings/data/client_import_api_gateway.dart';
import '../features/settings/data/data_exports_api_gateway.dart';
import '../features/settings/data/devices_api_gateway.dart';
import '../features/settings/data/documents_api_gateway.dart';
import '../features/settings/data/messages_api_gateway.dart';
import '../features/settings/data/reports_api_gateway.dart';
import '../features/settings/data/resources_api_gateway.dart';
import '../features/settings/data/schedule_api_gateway.dart';
import '../features/settings/data/session_notes_api_gateway.dart';
import '../features/settings/data/setup_api_gateway.dart';
import '../features/settings/data/skip_reasons_api_gateway.dart';
import '../features/settings/data/staff_schedule_api_gateway.dart';
import '../features/settings/data/team_api_gateway.dart';
import 'app.dart';

/// Raíz de composición: el único sitio que conoce a la vez los puertos y quién los
/// implementa.
Widget composeApp(AppConfig config) {
  final apiClient = ApiClient(baseUrl: config.apiBaseUrl);
  final branches = BranchDirectory(apiClient);
  return ProviderScope(
    retry: noRetry,
    overrides: [
      accessGatewayProvider.overrideWithValue(AccessApiGateway(apiClient)),
      // El prefijo de los teléfonos es el del país del centro de quien ha entrado.
      phonePrefixProvider.overrideWith(
        (ref) => switch (ref.watch(sessionControllerProvider)) {
          SessionOpen(:final center) => center.phonePrefix,
          _ => '',
        },
      ),
      identityProviderProvider.overrideWithValue(
        KeycloakIdentityProvider(
          issuer: config.identityIssuer,
          clientId: config.identityClientId,
        ),
      ),
      deviceTokenStoreProvider.overrideWithValue(
        const SecureDeviceTokenStore(),
      ),
      installedAppProvider.overrideWithValue(const PackageInstalledApp()),
      agendaGatewayProvider.overrideWithValue(
        AgendaApiGateway(apiClient, branches),
      ),
      sessionGatewayProvider.overrideWithValue(SessionApiGateway(apiClient)),
      bookingGatewayProvider.overrideWithValue(
        BookingApiGateway(apiClient, branches),
      ),
      photoCaptureProvider.overrideWithValue(
        ({required onTaken, required onCancel}) =>
            CameraCaptureView(onTaken: onTaken, onCancel: onCancel),
      ),
      clientModeGatewayProvider.overrideWithValue(
        ClientModeApiGateway(apiClient),
      ),
      cashGatewayProvider.overrideWithValue(
        CashApiGateway(apiClient, branches),
      ),
      pdfViewProvider.overrideWithValue((bytes) => PdfxView(bytes: bytes)),
      clientsGatewayProvider.overrideWithValue(
        ClientsApiGateway(apiClient, branches),
      ),
      businessGatewayProvider.overrideWithValue(
        BusinessApiGateway(apiClient, branches),
      ),
      teamGatewayProvider.overrideWithValue(TeamApiGateway(apiClient)),
      catalogGatewayProvider.overrideWithValue(CatalogApiGateway(apiClient)),
      resourcesGatewayProvider.overrideWithValue(
        ResourcesApiGateway(apiClient, branches),
      ),
      documentsGatewayProvider.overrideWithValue(
        DocumentsApiGateway(apiClient, branches),
      ),
      centerRulesGatewayProvider.overrideWithValue(
        CenterRulesApiGateway(apiClient),
      ),
      messagesGatewayProvider.overrideWithValue(MessagesApiGateway(apiClient)),
      devicesGatewayProvider.overrideWithValue(DevicesApiGateway(apiClient)),
      setupGatewayProvider.overrideWithValue(SetupApiGateway(apiClient)),
      dataExportsGatewayProvider.overrideWithValue(
        DataExportsApiGateway(apiClient),
      ),
      fileSaverProvider.overrideWithValue(saveFileWithSystemDialog),
      clientImportGatewayProvider.overrideWithValue(
        ClientImportApiGateway(apiClient),
      ),
      filePickerProvider.overrideWithValue(pickFileWithSystemDialog),
      offlineOutboxProvider.overrideWithValue(const SecureOfflineOutbox()),
      reportsGatewayProvider.overrideWithValue(
        ReportsApiGateway(apiClient, branches),
      ),
      linkOpenerProvider.overrideWithValue(openLinkWithSystem),
      ticketPrintingProvider.overrideWithValue(systemTicketPrinting()),
      screenOffProvider.overrideWithValue(screenOffFromSystem()),
      remindersGatewayProvider.overrideWithValue(
        RemindersApiGateway(apiClient, branches),
      ),
      imagePickerProvider.overrideWithValue(pickImageWithSystemDialog),
      sessionNotesGatewayProvider.overrideWithValue(
        SessionNotesApiGateway(apiClient),
      ),
      skipReasonsGatewayProvider.overrideWithValue(
        SkipReasonsApiGateway(apiClient),
      ),
      staffScheduleGatewayProvider.overrideWithValue(
        StaffScheduleApiGateway(apiClient, branches),
      ),
      scheduleGatewayProvider.overrideWithValue(
        ScheduleApiGateway(apiClient, branches),
      ),
      timePickerProvider.overrideWithValue(pickTimeWithMaterial),
      datePickerProvider.overrideWithValue(pickDateWithMaterial),
      cashSettingsGatewayProvider.overrideWithValue(
        CashSettingsApiGateway(apiClient),
      ),
    ],
    child: const EmbedApp(),
  );
}
