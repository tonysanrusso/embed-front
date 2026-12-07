import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/member_services.dart';
import '../domain/model/accepted_method.dart';
import '../domain/model/branch_contact.dart';
import '../domain/model/business_data.dart';
import '../domain/model/cash_rules.dart';
import '../domain/model/catalog.dart';
import '../domain/model/center_devices.dart';
import '../domain/model/center_messages.dart';
import '../domain/model/center_resources.dart';
import '../domain/model/center_rules.dart';
import '../domain/model/center_setup.dart';
import '../domain/model/center_templates.dart';
import '../domain/model/data_exports.dart';
import '../domain/model/distinct_day.dart';
import '../domain/model/session_notes.dart';
import '../domain/model/skip_reasons.dart';
import '../domain/model/staff_exception.dart';
import '../domain/model/staff_schedule.dart';
import '../domain/model/team_member.dart';
import '../domain/model/ticket_printer_setup.dart';
import '../domain/model/week_hours.dart';
import '../domain/port/business_gateway.dart';
import '../domain/port/cash_settings_gateway.dart';
import '../domain/port/catalog_gateway.dart';
import '../domain/port/center_rules_gateway.dart';
import '../domain/port/client_import_gateway.dart';
import '../domain/port/data_exports_gateway.dart';
import '../domain/port/devices_gateway.dart';
import '../domain/port/documents_gateway.dart';
import '../domain/port/messages_gateway.dart';
import '../domain/model/report.dart';
import '../domain/port/reports_gateway.dart';
import '../domain/port/resources_gateway.dart';
import '../domain/port/schedule_gateway.dart';
import '../domain/port/session_notes_gateway.dart';
import '../domain/port/setup_gateway.dart';
import '../domain/port/skip_reasons_gateway.dart';
import '../domain/port/staff_schedule_gateway.dart';
import '../domain/port/team_gateway.dart';

// Puertos de los ajustes, uno por apartado. Quién los implementa se decide en la raíz de
// composición (lib/app/composition.dart), y los tests ponen su doble.

final cashSettingsGatewayProvider = Provider<CashSettingsGateway>(
  (ref) => throw UnimplementedError(
    'cashSettingsGatewayProvider sin implementación',
  ),
);

/// Las reglas de caja del centro.
final cashRulesProvider = FutureProvider.autoDispose<CashRules>(
  (ref) => ref.watch(cashSettingsGatewayProvider).rules(),
);

/// Los métodos de pago del país, con los que el centro acepta.
final acceptedMethodsProvider =
    FutureProvider.autoDispose<List<AcceptedMethod>>(
      (ref) => ref.watch(cashSettingsGatewayProvider).methods(),
    );

/// La impresora de tickets del centro, o `null` si no tiene.
final ticketPrinterSetupProvider =
    FutureProvider.autoDispose<TicketPrinterSetup?>(
      (ref) => ref.watch(cashSettingsGatewayProvider).ticketPrinter(),
    );

final businessGatewayProvider = Provider<BusinessGateway>(
  (ref) =>
      throw UnimplementedError('businessGatewayProvider sin implementación'),
);

/// Los datos del negocio, con lo que el país del centro deja elegir.
final businessSheetProvider = FutureProvider.autoDispose<BusinessSheet>(
  (ref) => ref.watch(businessGatewayProvider).sheet(),
);

final scheduleGatewayProvider = Provider<ScheduleGateway>(
  (ref) =>
      throw UnimplementedError('scheduleGatewayProvider sin implementación'),
);

/// El horario normal del centro, por días de la semana.
final weekHoursProvider = FutureProvider.autoDispose<WeekHours>(
  (ref) => ref.watch(scheduleGatewayProvider).week(),
);

/// Los días por delante que no siguen la semana: cierres y días con horario propio.
final distinctDaysProvider = FutureProvider.autoDispose<DistinctDays>(
  (ref) => ref.watch(scheduleGatewayProvider).distinctDays(),
);

/// Los feriados del país en un año, con lo que el centro hace en cada uno.
final holidaysProvider = FutureProvider.autoDispose.family<List<Holiday>, int>(
  (ref, year) => ref.watch(scheduleGatewayProvider).holidays(year),
);

/// El logo del centro; `null` si no tiene.
final centerLogoProvider = FutureProvider.autoDispose<Uint8List?>(
  (ref) => ref.watch(businessGatewayProvider).logo(),
);

/// Dónde está el centro y cómo se le llama o se le escribe.
final branchContactProvider = FutureProvider.autoDispose<BranchContact>(
  (ref) => ref.watch(businessGatewayProvider).contact(),
);

final teamGatewayProvider = Provider<TeamGateway>(
  (ref) => throw UnimplementedError('teamGatewayProvider sin implementación'),
);

/// El equipo del centro, con lo que hace falta para rellenar una ficha.
final teamSheetProvider = FutureProvider.autoDispose<TeamSheet>(
  (ref) => ref.watch(teamGatewayProvider).sheet(),
);

/// Cuántas citas por venir tiene alguien del equipo. Se pide cada vez que se mira: las
/// citas cambian desde la agenda sin que Ajustes se entere.
final upcomingAppointmentsProvider = FutureProvider.autoDispose
    .family<int, String>(
      (ref, employeeId) =>
          ref.watch(teamGatewayProvider).upcomingAppointments(employeeId),
    );

/// Los servicios que hace alguien del equipo, entre los que el centro ofrece.
final memberServicesProvider = FutureProvider.autoDispose
    .family<MemberServices, String>((ref, employeeId) async {
      final catalog = await ref.watch(catalogProvider.future);
      final marked = await ref
          .watch(teamGatewayProvider)
          .servicesOf(employeeId);
      return MemberServices.of(catalog, marked);
    });

final staffScheduleGatewayProvider = Provider<StaffScheduleGateway>(
  (ref) => throw UnimplementedError(
    'staffScheduleGatewayProvider sin implementación',
  ),
);

/// Los turnos en uso del centro.
final workShiftsProvider = FutureProvider.autoDispose<List<WorkShift>>(
  (ref) => ref.watch(staffScheduleGatewayProvider).shifts(),
);

/// El cuadrante de una semana, contada desde la de hoy.
final rosterProvider = FutureProvider.autoDispose.family<Roster, int>(
  (ref, weeksAhead) =>
      ref.watch(staffScheduleGatewayProvider).roster(weeksAhead),
);

/// El horario de una profesional, por su identificador.
final staffScheduleProvider = FutureProvider.autoDispose
    .family<StaffSchedule, String>(
      (ref, employeeId) =>
          ref.watch(staffScheduleGatewayProvider).schedule(employeeId),
    );

/// Las ausencias y los cambios que le quedan por delante a una profesional.
final staffExceptionsProvider = FutureProvider.autoDispose
    .family<StaffExceptions, String>(
      (ref, employeeId) =>
          ref.watch(staffScheduleGatewayProvider).exceptions(employeeId),
    );

final catalogGatewayProvider = Provider<CatalogGateway>(
  (ref) =>
      throw UnimplementedError('catalogGatewayProvider sin implementación'),
);

/// El catálogo del centro: servicios y productos, por categorías.
final catalogProvider = FutureProvider.autoDispose<Catalog>(
  (ref) => ref.watch(catalogGatewayProvider).catalog(),
);

/// La ficha de un servicio, por su identificador.
final serviceSheetProvider = FutureProvider.autoDispose
    .family<ServiceSheet, String>(
      (ref, id) => ref.watch(catalogGatewayProvider).service(id),
    );

final resourcesGatewayProvider = Provider<ResourcesGateway>(
  (ref) =>
      throw UnimplementedError('resourcesGatewayProvider sin implementación'),
);

/// Los espacios y las máquinas en uso del centro.
final centerResourcesProvider = FutureProvider.autoDispose<CenterResources>(
  (ref) => ref.watch(resourcesGatewayProvider).resources(),
);

/// Los bloqueos de espacios y de máquinas que quedan por delante.
final resourceBlocksProvider = FutureProvider.autoDispose<ResourceBlocks>(
  (ref) => ref.watch(resourcesGatewayProvider).blocks(),
);

final documentsGatewayProvider = Provider<DocumentsGateway>(
  (ref) =>
      throw UnimplementedError('documentsGatewayProvider sin implementación'),
);

/// Los documentos del centro y la biblioteca de la que puede copiar.
final centerTemplatesProvider = FutureProvider.autoDispose<CenterTemplates>(
  (ref) => ref.watch(documentsGatewayProvider).templates(),
);

final sessionNotesGatewayProvider = Provider<SessionNotesGateway>(
  (ref) => throw UnimplementedError(
    'sessionNotesGatewayProvider sin implementación',
  ),
);

/// Las plantillas de notas de sesión del centro, las que se usan y las que no.
final noteTemplatesProvider = FutureProvider.autoDispose<List<NoteTemplate>>(
  (ref) => ref.watch(sessionNotesGatewayProvider).templates(),
);

final skipReasonsGatewayProvider = Provider<SkipReasonsGateway>(
  (ref) =>
      throw UnimplementedError('skipReasonsGatewayProvider sin implementación'),
);

/// Los motivos que el centro ofrece al saltarse un paso.
final centerSkipReasonsProvider =
    FutureProvider.autoDispose<List<SkipReasonEntry>>(
      (ref) => ref.watch(skipReasonsGatewayProvider).reasons(),
    );

final centerRulesGatewayProvider = Provider<CenterRulesGateway>(
  (ref) =>
      throw UnimplementedError('centerRulesGatewayProvider sin implementación'),
);

/// Las reglas de reserva del centro.
final bookingRulesProvider = FutureProvider.autoDispose<BookingRules>(
  (ref) => ref.watch(centerRulesGatewayProvider).bookingRules(),
);

/// Los meses que vale un cuestionario de salud completo.
final questionnaireMonthsProvider = FutureProvider.autoDispose<int>(
  (ref) => ref.watch(centerRulesGatewayProvider).questionnaireMonths(),
);

final messagesGatewayProvider = Provider<MessagesGateway>(
  (ref) =>
      throw UnimplementedError('messagesGatewayProvider sin implementación'),
);

/// Los textos de los mensajes a la clienta, uno por mensaje y canal.
final centerMessagesProvider = FutureProvider.autoDispose<List<CenterMessage>>(
  (ref) => ref.watch(messagesGatewayProvider).messages(),
);

final devicesGatewayProvider = Provider<DevicesGateway>(
  (ref) =>
      throw UnimplementedError('devicesGatewayProvider sin implementación'),
);

/// Los dispositivos vinculados al centro, con acceso o ya sin él.
final centerDevicesProvider = FutureProvider.autoDispose<CenterDevices>(
  (ref) => ref.watch(devicesGatewayProvider).devices(),
);

final dataExportsGatewayProvider = Provider<DataExportsGateway>(
  (ref) =>
      throw UnimplementedError('dataExportsGatewayProvider sin implementación'),
);

/// Las copias de los datos del centro que se han pedido.
final dataExportsProvider = FutureProvider.autoDispose<DataExports>(
  (ref) => ref.watch(dataExportsGatewayProvider).exports(),
);

final reportsGatewayProvider = Provider<ReportsGateway>(
  (ref) =>
      throw UnimplementedError('reportsGatewayProvider sin implementación'),
);

/// Qué día es hoy en la sede: de él salen los periodos de los informes.
final reportsTodayProvider = FutureProvider.autoDispose<DateTime>(
  (ref) => ref.watch(reportsGatewayProvider).today(),
);

/// Un informe de un bloque en un periodo.
final reportProvider = FutureProvider.autoDispose.family<Report, ReportQuery>(
  (ref, query) => ref.watch(reportsGatewayProvider).report(query),
);

final clientImportGatewayProvider = Provider<ClientImportGateway>(
  (ref) => throw UnimplementedError(
    'clientImportGatewayProvider sin implementación',
  ),
);

final setupGatewayProvider = Provider<SetupGateway>(
  (ref) => throw UnimplementedError('setupGatewayProvider sin implementación'),
);

/// Por dónde va la puesta en marcha del centro.
final setupProgressProvider = FutureProvider.autoDispose<SetupProgress>(
  (ref) => ref.watch(setupGatewayProvider).progress(),
);

/// Los servicios que la plataforma propone a un centro como este.
final baseCatalogProvider = FutureProvider.autoDispose<List<BaseService>>(
  (ref) => ref.watch(setupGatewayProvider).baseCatalog(),
);
