import 'dart:typed_data';

import 'package:embed_staff/features/settings/domain/model/screen_lock.dart';
import 'package:embed_staff/features/settings/domain/model/list_order.dart';
import 'package:embed_staff/features/settings/domain/model/activity_entry.dart';
import 'package:embed_staff/features/settings/domain/model/accepted_method.dart';
import 'package:embed_staff/features/settings/domain/model/branch_contact.dart';
import 'package:embed_staff/features/settings/domain/model/business_data.dart';
import 'package:embed_staff/features/settings/domain/model/cash_rules.dart';
import 'package:embed_staff/features/settings/domain/model/catalog.dart';
import 'package:embed_staff/features/settings/domain/model/center_devices.dart';
import 'package:embed_staff/features/settings/domain/model/center_messages.dart';
import 'package:embed_staff/features/settings/domain/model/center_resources.dart';
import 'package:embed_staff/features/settings/domain/model/center_rules.dart';
import 'package:embed_staff/features/settings/domain/model/center_setup.dart';
import 'package:embed_staff/features/settings/domain/model/center_templates.dart';
import 'package:embed_staff/features/settings/domain/model/client_import.dart';
import 'package:embed_staff/features/settings/domain/model/clinical_access.dart';
import 'package:embed_staff/features/settings/domain/model/data_exports.dart';
import 'package:embed_staff/features/settings/domain/model/distinct_day.dart';
import 'package:embed_staff/features/settings/domain/model/report.dart';
import 'package:embed_staff/features/settings/domain/model/session_notes.dart';
import 'package:embed_staff/features/settings/domain/model/settings_failure.dart';
import 'package:embed_staff/features/settings/domain/model/ticket_printer_setup.dart';
import 'package:embed_staff/features/settings/domain/model/skip_reasons.dart';
import 'package:embed_staff/features/settings/domain/model/staff_exception.dart';
import 'package:embed_staff/features/settings/domain/model/staff_schedule.dart';
import 'package:embed_staff/features/settings/domain/model/team_member.dart';
import 'package:embed_staff/features/settings/domain/model/week_hours.dart';
import 'package:embed_staff/features/settings/domain/port/business_gateway.dart';
import 'package:embed_staff/features/settings/domain/port/cash_settings_gateway.dart';
import 'package:embed_staff/features/settings/domain/port/catalog_gateway.dart';
import 'package:embed_staff/features/settings/domain/port/center_rules_gateway.dart';
import 'package:embed_staff/features/settings/domain/port/client_import_gateway.dart';
import 'package:embed_staff/features/settings/domain/port/data_exports_gateway.dart';
import 'package:embed_staff/features/settings/domain/port/devices_gateway.dart';
import 'package:embed_staff/features/settings/domain/port/documents_gateway.dart';
import 'package:embed_staff/features/settings/domain/port/messages_gateway.dart';
import 'package:embed_staff/features/settings/domain/port/reports_gateway.dart';
import 'package:embed_staff/features/settings/domain/port/resources_gateway.dart';
import 'package:embed_staff/features/settings/domain/port/schedule_gateway.dart';
import 'package:embed_staff/features/settings/domain/port/session_notes_gateway.dart';
import 'package:embed_staff/features/settings/domain/port/setup_gateway.dart';
import 'package:embed_staff/features/settings/domain/port/skip_reasons_gateway.dart';
import 'package:embed_staff/features/settings/domain/port/staff_schedule_gateway.dart';
import 'package:embed_staff/features/settings/domain/port/team_gateway.dart';

/// Un servicio de un tirón, sin limpieza después y sin días que dejar entre sesiones.
const plainTiming = ServiceTiming(
  phases: [],
  cleanupMinutes: 0,
  cleanupBusy: false,
  minDaysBetween: null,
);

/// Los datos de un negocio de mentira, en Perú: le falta elegir régimen.
class FakeBusinessGateway implements BusinessGateway {
  BusinessData dataNow = const BusinessData(
    tradeName: 'Estética Lumière',
    legalName: 'Lumière S.A.C.',
    taxId: '20601234567',
    taxRegimeCode: null,
    centerTypes: {'AESTHETIC'},
    clientTerm: 'CLIENTA',
  );

  /// Si se pone, el siguiente guardado falla con él.
  SettingsFailure? failure;

  @override
  Future<BusinessSheet> sheet() async => BusinessSheet(
    data: dataNow,
    taxRegimes: const [
      TaxRegime(code: 'NRUS', name: 'Nuevo RUS'),
      TaxRegime(code: 'RMT', name: 'Régimen MYPE Tributario'),
    ],
    taxIdName: 'RUC',
    taxIdDigitsOnly: true,
    // Los que la plataforma tenga dados de alta: no son siempre los mismos.
    centerTypes: const [
      CenterTypeOption(code: 'AESTHETIC', name: 'Estética'),
      CenterTypeOption(code: 'HAIR', name: 'Peluquería y barbería'),
    ],
    clientTerms: const [
      ClientTermOption(code: 'CLIENTE', plural: 'clientes'),
      ClientTermOption(code: 'CLIENTA', plural: 'clientas'),
      ClientTermOption(code: 'PACIENTE', plural: 'pacientes'),
    ],
  );

  /// El contacto de la sede: tiene dirección y teléfono, y le falta el WhatsApp.
  BranchContact contactNow = const BranchContact(
    address: 'Av. Larco 345, Miraflores',
    phone: '(01) 444 5566',
    whatsapp: null,
  );

  @override
  Future<BranchContact> contact() async => contactNow;

  /// El logo guardado; el centro empieza sin él.
  Uint8List? logoNow;

  @override
  Future<Uint8List?> logo() async => logoNow;

  @override
  Future<void> saveLogo(Uint8List image) async {
    final failure = this.failure;
    if (failure != null) {
      this.failure = null;
      throw failure;
    }
    logoNow = image;
  }

  @override
  Future<void> removeLogo() async => logoNow = null;

  @override
  Future<BranchContact> saveContact(BranchContact contact) async {
    final failure = this.failure;
    if (failure != null) {
      this.failure = null;
      throw failure;
    }
    return contactNow = contact;
  }

  @override
  Future<BusinessData> save(BusinessData data) async {
    final failure = this.failure;
    if (failure != null) {
      this.failure = null;
      throw failure;
    }
    return dataNow = data;
  }
}

/// La configuración de la caja de un centro, de mentira: acepta efectivo y Yape, y no
/// Plin.
class FakeCashSettingsGateway implements CashSettingsGateway {
  CashRules rulesNow = const CashRules(
    discountLimitPercent: 10,
    lateDeposit: LateDepositPolicy.retain,
    creditExpiryMonths: null,
  );

  final enabled = <String>{'efectivo', 'yape'};

  /// Si se pone, la siguiente operación falla con él.
  SettingsFailure? failure;

  /// Las reglas no se pueden leer: no hay conexión.
  bool rulesUnreachable = false;

  /// Cuántas veces se han guardado las reglas.
  int saves = 0;

  void _failIfAsked() {
    final failure = this.failure;
    if (failure != null) {
      this.failure = null;
      throw failure;
    }
  }

  @override
  Future<CashRules> rules() async {
    if (rulesUnreachable) {
      throw const SettingsFailure(SettingsFailureReason.unreachable);
    }
    return rulesNow;
  }

  @override
  Future<CashRules> saveRules(CashRules rules) async {
    _failIfAsked();
    saves++;
    return rulesNow = rules;
  }

  /// El orden en el que la caja los ofrece.
  List<String> order = ['efectivo', 'yape', 'plin'];

  static const _names = {
    'efectivo': 'Efectivo',
    'yape': 'Yape',
    'plin': 'Plin',
  };

  /// Lo que cuesta cobrar con cada método; el que no está, nada.
  final fees = <String, MethodFee>{};

  @override
  Future<List<AcceptedMethod>> methods() async => [
    for (final id in order)
      AcceptedMethod(
        id: id,
        name: _names[id]!,
        enabled: enabled.contains(id),
        cash: id == 'efectivo',
        fee: fees[id] ?? MethodFee.none,
      ),
  ];

  @override
  Future<void> setMethodFee(String methodId, MethodFee fee) async {
    _failIfAsked();
    fees[methodId] = fee;
  }

  @override
  Future<void> orderMethods(List<String> methodIds) async {
    _failIfAsked();
    order = methodIds;
  }

  @override
  Future<void> setMethod(String methodId, {required bool enabled}) async {
    _failIfAsked();
    if (enabled) {
      this.enabled.add(methodId);
    } else {
      this.enabled.remove(methodId);
    }
  }

  /// La impresora de tickets del centro, que nace sin ninguna; las veces que se ha
  /// guardado, y los rollos para los que se ha pedido un ticket de prueba.
  TicketPrinterSetup? printerNow;
  int printerSaves = 0;
  final samplesAsked = <PrinterRoll>[];

  @override
  Future<TicketPrinterSetup?> ticketPrinter() async => printerNow;

  @override
  Future<void> saveTicketPrinter(TicketPrinterSetup? printer) async {
    _failIfAsked();
    printerSaves++;
    printerNow = printer;
  }

  /// El ticket de prueba ocupa 5 bytes.
  @override
  Future<Uint8List> sampleTicket(PrinterRoll roll) async {
    _failIfAsked();
    samplesAsked.add(roll);
    return Uint8List.fromList([37, 80, 68, 70, 45]);
  }
}

/// El horario de un centro de mentira: de lunes a viernes de 9 a 20, los sábados de 9 a 14
/// y los domingos cerrado.
class FakeScheduleGateway implements ScheduleGateway {
  WeekHours weekNow = WeekHours({
    for (final day in [1, 2, 3, 4, 5])
      day: const [OpeningSlot(opens: 9 * 60, closes: 20 * 60)],
    6: const [OpeningSlot(opens: 9 * 60, closes: 14 * 60)],
  });

  /// Las citas que el horario guardado deja fuera.
  int affected = 0;

  /// Si se pone, el siguiente guardado falla con él.
  SettingsFailure? failure;

  @override
  Future<WeekHours> week() async => weekNow;

  @override
  Future<WeekHours> saveWeek(WeekHours week) async {
    final failure = this.failure;
    if (failure != null) {
      this.failure = null;
      throw failure;
    }
    return weekNow = week;
  }

  @override
  Future<int> affectedAppointments() async => affected;

  /// Los días de la última vez que se preguntó por unos concretos.
  (DateTime, DateTime)? reviewed;

  @override
  Future<int> affectedAppointmentsBetween(DateTime from, DateTime to) async {
    reviewed = (from, to);
    return affected;
  }

  /// Hoy en la sede: un viernes de noviembre.
  final today = DateTime(2026, 11, 20);

  /// Los días distintos, pasados y por venir, como los guarda el servidor.
  final distinct = <DistinctDay>[
    DistinctDay.closure(
      id: 'vacaciones',
      from: DateTime(2027, 2, 1),
      to: DateTime(2027, 2, 15),
      reason: 'Vacaciones del centro',
    ),
    DistinctDay.hours(
      day: DateTime(2026, 12, 24),
      slots: const [OpeningSlot(opens: 9 * 60, closes: 14 * 60)],
      reason: 'Nochebuena',
    ),
    DistinctDay.closure(
      id: 'inventario',
      from: DateTime(2026, 10, 1),
      to: DateTime(2026, 10, 1),
      reason: 'Inventario de octubre',
    ),
  ];

  /// Los feriados que el centro ha decidido abrir.
  final openHolidays = <String>{};

  var _closures = 0;

  @override
  Future<DistinctDays> distinctDays() async =>
      DistinctDays(today: today, all: distinct);

  @override
  Future<void> addClosure({
    required DateTime from,
    required DateTime to,
    String? reason,
  }) async {
    _failIfAsked();
    distinct.add(
      DistinctDay.closure(
        id: 'cierre-${++_closures}',
        from: from,
        to: to,
        reason: reason,
      ),
    );
  }

  @override
  Future<void> saveSpecialDay({
    required DateTime day,
    required List<OpeningSlot> slots,
    String? reason,
  }) async {
    _failIfAsked();
    distinct
      ..removeWhere((other) => !other.closed && other.from == day)
      ..add(DistinctDay.hours(day: day, slots: slots, reason: reason));
  }

  @override
  Future<void> removeDistinctDay(DistinctDay day) async => distinct.remove(day);

  @override
  Future<List<Holiday>> holidays(int year) async => [
    for (final (id, day, name) in [
      ('santos', DateTime(2026, 11, 1), 'Todos los Santos'),
      ('inmaculada', DateTime(2026, 12, 8), 'Inmaculada Concepción'),
      ('navidad', DateTime(2026, 12, 25), 'Navidad'),
      ('nuevo', DateTime(2027, 1, 1), 'Año Nuevo'),
    ])
      if (day.year == year)
        Holiday(id: id, day: day, name: name, open: openHolidays.contains(id)),
  ];

  @override
  Future<void> decideHoliday(String holidayId, {required bool open}) async {
    _failIfAsked();
    if (open) {
      openHolidays.add(holidayId);
    } else {
      openHolidays.remove(holidayId);
    }
  }

  void _failIfAsked() {
    final failure = this.failure;
    if (failure != null) {
      this.failure = null;
      throw failure;
    }
  }
}

/// El equipo de un centro, de mentira: Camila atiende, Rosa lleva la recepción y no tiene
/// PIN, Valeria hace de todo y Zoe ya no trabaja aquí.
class FakeTeamGateway implements TeamGateway {
  /// Si no es `null`, lo próximo que se guarde falla así.
  SettingsFailure? failure;

  /// Los PIN que se han puesto, por persona.
  final pins = <String, String>{};

  /// Las citas por venir de cada persona; quien no está no tiene ninguna.
  final upcoming = <String, int>{};

  /// De las que se pasen, cuántas no caben.
  var handoverLeft = 0;

  /// Los traspasos hechos: de quién a quién.
  final handovers = <(String, String)>[];

  @override
  Future<int> upcomingAppointments(String id) async => upcoming[id] ?? 0;

  @override
  Future<HandoverResult> handOver(String fromId, TeamMember to) async {
    _failIfTold();
    handovers.add((fromId, to.id));
    final all = upcoming[fromId] ?? 0;
    upcoming[fromId] = handoverLeft;
    return HandoverResult(
      toName: to.data.fullName,
      moved: all - handoverLeft,
      left: [
        for (var index = 0; index < handoverLeft; index++)
          HandoverLeft(
            at: DateTime(2027, 3, 1, 12),
            clientName: 'Luz Vega',
            message: 'El hueco ya está ocupado',
          ),
      ],
    );
  }

  /// Los servicios que tiene marcados cada persona.
  final services = <String, Set<String>>{
    'e1': {'s1'},
  };
  var _next = 10;

  List<TeamMember> members = const [
    TeamMember(
      id: 'e1',
      pinSet: true,
      data: TeamMemberData(
        fullName: 'Camila Torres',
        roles: {TeamRole.professional},
        levelId: 'l2',
        color: '#3E5C76',
        clinicalPermission: true,
        schedulingPermission: false,
        chargingPermission: false,
        active: true,
      ),
    ),
    TeamMember(
      id: 'e2',
      pinSet: false,
      data: TeamMemberData(
        fullName: 'Rosa Mendoza',
        roles: {TeamRole.reception},
        clinicalPermission: false,
        schedulingPermission: false,
        chargingPermission: false,
        active: true,
      ),
    ),
    TeamMember(
      id: 'e3',
      pinSet: true,
      data: TeamMemberData(
        fullName: 'Valeria Quispe',
        roles: {TeamRole.professional, TeamRole.admin},
        email: 'valeria@lumiere.test',
        clinicalPermission: true,
        schedulingPermission: false,
        chargingPermission: false,
        active: true,
      ),
    ),
    TeamMember(
      id: 'e4',
      pinSet: true,
      data: TeamMemberData(
        fullName: 'Zoe Antigua',
        roles: {TeamRole.professional},
        clinicalPermission: true,
        schedulingPermission: false,
        chargingPermission: false,
        active: false,
      ),
    ),
  ];

  /// Los niveles del centro: Camila es sénior y nadie es júnior.
  List<TeamLevel> levels = const [
    TeamLevel(id: 'l1', name: 'Junior'),
    TeamLevel(id: 'l2', name: 'Senior'),
  ];

  @override
  Future<void> addLevel(String name) async {
    _failIfTold();
    levels = [...levels, TeamLevel(id: 'l${_next++}', name: name)];
  }

  @override
  Future<void> moveLevel(String id, int step) async {
    _failIfTold();
    levels = moved(levels, levels.indexWhere((level) => level.id == id), step);
  }

  @override
  Future<void> renameLevel(String id, String name) async {
    _failIfTold();
    levels = [
      for (final level in levels)
        level.id == id ? TeamLevel(id: id, name: name) : level,
    ];
  }

  @override
  Future<void> removeLevel(String id) async {
    _failIfTold();
    levels = [
      for (final level in levels)
        if (level.id != id) level,
    ];
  }

  TeamMember named(String fullName) =>
      members.firstWhere((member) => member.data.fullName == fullName);

  void _failIfTold() {
    final failure = this.failure;
    if (failure != null) {
      this.failure = null;
      throw failure;
    }
  }

  @override
  Future<TeamSheet> sheet() async => TeamSheet(
    members: members,
    levels: levels,
    documentKinds: const [
      DocumentKind(code: 'DNI', name: 'DNI', digitsOnly: true),
      DocumentKind(code: 'CE', name: 'Carné de extranjería', digitsOnly: false),
    ],
  );

  @override
  Future<TeamMember> add(TeamMemberData data) async {
    _failIfTold();
    final added = TeamMember(id: 'e${_next++}', data: data, pinSet: false);
    members = [...members, added];
    return added;
  }

  @override
  Future<TeamMember> save(String id, TeamMemberData data) async {
    _failIfTold();
    final saved = TeamMember(
      id: id,
      data: data,
      pinSet: members.firstWhere((member) => member.id == id).pinSet,
    );
    members = [for (final member in members) member.id == id ? saved : member];
    return saved;
  }

  @override
  Future<Set<String>> servicesOf(String id) async => {...?services[id]};

  @override
  Future<Set<String>> setServices(String id, Set<String> serviceIds) async {
    _failIfTold();
    services[id] = {...serviceIds};
    return {...serviceIds};
  }

  @override
  Future<void> setPin(String id, String pin) async {
    _failIfTold();
    pins[id] = pin;
    members = [
      for (final member in members)
        member.id == id
            ? TeamMember(id: id, data: member.data, pinSet: true)
            : member,
    ];
  }
}

/// Los turnos y los horarios de un centro, de mentira: hay turno de mañana y de tarde, y
/// todas siguen el horario del centro hasta que se les pone otro.
class FakeStaffScheduleGateway implements StaffScheduleGateway {
  /// Si no es `null`, lo próximo que se guarde falla así.
  SettingsFailure? failure;
  var _next = 10;

  /// El día de hoy en la sede: un viernes.
  final today = DateTime(2026, 11, 20);

  /// Las semanas del cuadrante que se han pedido, contadas desde la de hoy.
  final rosterWeeks = <int>[];

  /// Esta semana Camila trabaja de lunes a viernes, partido, y el miércoles está de
  /// vacaciones; las demás semanas, nadie tiene horario.
  @override
  Future<Roster> roster(int weeksAhead) async {
    rosterWeeks.add(weeksAhead);
    const shift = RosterDay(
      kind: RosterDayKind.working,
      slots: [
        OpeningSlot(opens: 9 * 60, closes: 14 * 60),
        OpeningSlot(opens: 16 * 60, closes: 20 * 60),
      ],
    );
    return Roster(
      monday: DateTime(2026, 11, 16 + 7 * weeksAhead),
      today: today,
      days: {
        if (weeksAhead == 0)
          'e1': const [
            shift,
            shift,
            RosterDay(kind: RosterDayKind.vacation),
            shift,
            shift,
            RosterDay.off,
            RosterDay.off,
          ],
      },
    );
  }

  List<WorkShift> shiftsNow = const [
    WorkShift(
      id: 's1',
      name: 'Mañana',
      slots: [OpeningSlot(opens: 9 * 60, closes: 15 * 60)],
    ),
    WorkShift(
      id: 's2',
      name: 'Tarde',
      slots: [OpeningSlot(opens: 14 * 60, closes: 20 * 60)],
    ),
  ];

  /// El último horario que se le ha puesto a cada cual.
  final assigned = <String, StaffPattern>{};

  void _failIfTold() {
    final failure = this.failure;
    if (failure != null) {
      this.failure = null;
      throw failure;
    }
  }

  @override
  Future<List<WorkShift>> shifts() async => shiftsNow;

  @override
  Future<void> addShift(String name, List<OpeningSlot> slots) async {
    _failIfTold();
    shiftsNow = [
      ...shiftsNow,
      WorkShift(id: 's${_next++}', name: name, slots: slots),
    ];
  }

  @override
  Future<void> saveShift(
    String id,
    String name,
    List<OpeningSlot> slots,
  ) async {
    _failIfTold();
    shiftsNow = [
      for (final shift in shiftsNow)
        shift.id == id ? WorkShift(id: id, name: name, slots: slots) : shift,
    ];
  }

  @override
  Future<void> removeShift(String id) async {
    _failIfTold();
    shiftsNow = [
      for (final shift in shiftsNow)
        if (shift.id != id) shift,
    ];
  }

  @override
  Future<StaffSchedule> schedule(String employeeId) async {
    final since = StaffPattern.center(from: DateTime(2026));
    final latest = assigned[employeeId] ?? since;
    final later = latest.from.isAfter(today);
    return StaffSchedule(
      today: today,
      current: later ? since : latest,
      upcoming: later ? latest : null,
      shifts: shiftsNow,
    );
  }

  @override
  Future<void> assign(String employeeId, StaffPattern pattern) async {
    _failIfTold();
    assigned[employeeId] = pattern;
  }

  /// Las ausencias y los cambios apuntados a cada cual.
  final exceptionsOf = <String, List<StaffException>>{};

  @override
  Future<StaffExceptions> exceptions(String employeeId) async =>
      StaffExceptions(
        today: today,
        upcoming: exceptionsOf[employeeId] ?? const [],
      );

  @override
  Future<void> addException(String employeeId, StaffExceptionData data) async {
    _failIfTold();
    exceptionsOf[employeeId] = [
      ...?exceptionsOf[employeeId],
      StaffException(id: 'x${_next++}', data: data),
    ];
  }

  @override
  Future<void> removeException(String id) async {
    _failIfTold();
    for (final entry in exceptionsOf.entries.toList()) {
      exceptionsOf[entry.key] = [
        for (final exception in entry.value)
          if (exception.id != id) exception,
      ];
    }
  }
}

/// El catálogo de un centro, de mentira: dos categorías de servicios y una de productos.
/// Hay un servicio sencillo, uno con variantes, uno por fases y uno que ya no se ofrece.
class FakeCatalogGateway implements CatalogGateway {
  /// Si no es `null`, lo próximo que se guarde falla así.
  SettingsFailure? failure;
  var _next = 10;

  List<CatalogCategory> categories = const [
    CatalogCategory(id: 'c1', kind: CatalogKind.service, name: 'Faciales'),
    CatalogCategory(id: 'c2', kind: CatalogKind.service, name: 'Depilación'),
    CatalogCategory(id: 'p1', kind: CatalogKind.product, name: 'Cosmética'),
  ];

  List<ServiceSheet> sheets = const [
    ServiceSheet(
      id: 's1',
      basics: ServiceBasics(
        name: 'Limpieza facial',
        categoryId: 'c1',
        price: 120,
        durationMinutes: 60,
        professionalIds: {'pr1', 'pr2'},
        active: true,
      ),
      variants: [],
      timing: plainTiming,
      deposit: ServiceDeposit.none,
      levelPrices: {},
      professionalPrices: {},
      roomIds: {},
      equipmentIds: {},
    ),
    ServiceSheet(
      id: 's2',
      basics: ServiceBasics(
        name: 'Depilación láser',
        categoryId: 'c2',
        price: 80,
        durationMinutes: null,
        professionalIds: {'pr1'},
        active: true,
      ),
      variants: [
        ServiceVariant(
          id: 'v1',
          name: 'Axilas',
          durationMinutes: 20,
          price: 80,
        ),
        ServiceVariant(
          id: 'v2',
          name: 'Piernas',
          durationMinutes: 60,
          price: 250,
        ),
      ],
      timing: plainTiming,
      deposit: ServiceDeposit.none,
      levelPrices: {},
      professionalPrices: {},
      roomIds: {},
      equipmentIds: {},
    ),
    ServiceSheet(
      id: 's3',
      basics: ServiceBasics(
        name: 'Tinte',
        categoryId: 'c1',
        price: 150,
        durationMinutes: null,
        professionalIds: {'pr2'},
        active: true,
      ),
      variants: [],
      timing: ServiceTiming(
        phases: [
          ServicePhase(kind: PhaseKind.work, minutes: 30),
          ServicePhase(kind: PhaseKind.wait, minutes: 30),
          ServicePhase(kind: PhaseKind.work, minutes: 20),
        ],
        cleanupMinutes: 0,
        cleanupBusy: false,
        minDaysBetween: null,
      ),
      deposit: ServiceDeposit.none,
      levelPrices: {},
      professionalPrices: {},
      roomIds: {},
      equipmentIds: {},
    ),
    ServiceSheet(
      id: 's4',
      basics: ServiceBasics(
        name: 'Peeling antiguo',
        categoryId: 'c1',
        price: 90,
        durationMinutes: 45,
        professionalIds: {},
        active: false,
      ),
      variants: [],
      timing: plainTiming,
      deposit: ServiceDeposit.none,
      levelPrices: {},
      professionalPrices: {},
      roomIds: {},
      equipmentIds: {},
    ),
  ];

  List<ProductItem> products = const [
    ProductItem(
      id: 'pd1',
      data: ProductData(
        name: 'Sérum de vitamina C',
        categoryId: 'p1',
        price: 140,
        active: true,
      ),
    ),
  ];

  ServiceBasics serviceNamed(String name) =>
      sheets.firstWhere((sheet) => sheet.basics.name == name).basics;

  void _failIfTold() {
    final failure = this.failure;
    if (failure != null) {
      this.failure = null;
      throw failure;
    }
  }

  /// Los impuestos entre los que el centro elige; sin ninguno, no se pregunta.
  List<TaxOption> taxes = const [];

  /// Lo que se ha subido o bajado, y cuánto.
  final moves = <({String id, int step})>[];

  @override
  Future<void> moveService(String id, int step) async {
    _failIfTold();
    moves.add((id: id, step: step));
    final index = sheets.indexWhere((sheet) => sheet.id == id);
    sheets = moved(sheets, index, step);
  }

  @override
  Future<void> moveProduct(String id, int step) async {
    _failIfTold();
    moves.add((id: id, step: step));
    final index = products.indexWhere((product) => product.id == id);
    products = moved(products, index, step);
  }

  @override
  Future<Catalog> catalog() async => Catalog(
    taxes: taxes,
    categories: categories,
    services: [
      for (final sheet in sheets)
        ServiceRow(
          id: sheet.id,
          categoryId: sheet.basics.categoryId!,
          name: sheet.basics.name,
          price: sheet.basics.price!,
          durationMinutes: sheet.basics.durationMinutes,
          phased: sheet.phasedMinutes != null,
          active: sheet.basics.active,
        ),
    ],
    products: products,
    professionals: const [
      CatalogProfessional(id: 'pr1', name: 'Camila Torres'),
      CatalogProfessional(id: 'pr2', name: 'Lucía Paredes'),
    ],
    levels: const [
      CatalogLevel(id: 'l1', name: 'Junior'),
      CatalogLevel(id: 'l2', name: 'Senior'),
    ],
    resources: FakeResourcesGateway.sample,
  );

  @override
  Future<ServiceSheet> service(String id) async =>
      sheets.firstWhere((sheet) => sheet.id == id);

  @override
  Future<ServiceSheet> addService(ServiceBasics basics) async {
    _failIfTold();
    final added = ServiceSheet(
      id: 's${_next++}',
      basics: basics,
      variants: const [],
      timing: plainTiming,
      deposit: ServiceDeposit.none,
      levelPrices: const {},
      professionalPrices: const {},
      roomIds: const {},
      equipmentIds: const {},
    );
    sheets = [...sheets, added];
    return added;
  }

  ServiceSheet sheetOf(String id) =>
      sheets.firstWhere((sheet) => sheet.id == id);

  /// Sustituye una ficha por otra hecha a partir de ella.
  ServiceSheet _replace(
    String id, {
    ServiceBasics? basics,
    List<ServiceVariant>? variants,
    Map<String, double>? levelPrices,
    Map<String, double>? professionalPrices,
    ServiceTiming? timing,
    ServiceDeposit? deposit,
    Set<String>? roomIds,
    Set<String>? equipmentIds,
    ServiceRequirements? requirements,
  }) {
    _failIfTold();
    final before = sheetOf(id);
    final saved = ServiceSheet(
      id: id,
      basics: basics ?? before.basics,
      variants: variants ?? before.variants,
      timing: timing ?? before.timing,
      deposit: deposit ?? before.deposit,
      levelPrices: levelPrices ?? before.levelPrices,
      professionalPrices: professionalPrices ?? before.professionalPrices,
      roomIds: roomIds ?? before.roomIds,
      equipmentIds: equipmentIds ?? before.equipmentIds,
      requirements: requirements ?? before.requirements,
    );
    sheets = [for (final sheet in sheets) sheet.id == id ? saved : sheet];
    return saved;
  }

  @override
  Future<ServiceSheet> saveService(String id, ServiceBasics basics) async =>
      _replace(id, basics: basics);

  @override
  Future<ServiceSheet> saveVariants(
    String id,
    List<ServiceVariant> variants,
  ) async => _replace(
    id,
    variants: [
      for (final variant in variants)
        ServiceVariant(
          id: variant.id ?? 'v${_next++}',
          name: variant.name,
          durationMinutes: variant.durationMinutes,
          price: variant.price,
          phases: variant.phases,
          levelPrices: variant.levelPrices,
        ),
    ],
  );

  @override
  Future<ServiceSheet> saveRequirements(
    String id,
    ServiceRequirements requirements,
  ) async => _replace(id, requirements: requirements);

  @override
  Future<ServiceSheet> saveResources(
    String id, {
    required Set<String> roomIds,
    required Set<String> equipmentIds,
  }) async => _replace(id, roomIds: roomIds, equipmentIds: equipmentIds);

  @override
  Future<ServiceSheet> saveTiming(String id, ServiceTiming timing) async =>
      _replace(id, timing: timing);

  @override
  Future<ServiceSheet> saveDeposit(String id, ServiceDeposit deposit) async =>
      _replace(id, deposit: deposit);

  @override
  Future<ServiceSheet> savePrices(
    String id, {
    required Map<String, double> levelPrices,
    required Map<String, double> professionalPrices,
  }) async => _replace(
    id,
    levelPrices: levelPrices,
    professionalPrices: professionalPrices,
  );
  @override
  Future<ProductItem> addProduct(ProductData data) async {
    _failIfTold();
    final added = ProductItem(id: 'pd${_next++}', data: data);
    products = [...products, added];
    return added;
  }

  @override
  Future<ProductItem> saveProduct(String id, ProductData data) async {
    _failIfTold();
    final saved = ProductItem(id: id, data: data);
    products = [
      for (final product in products) product.id == id ? saved : product,
    ];
    return saved;
  }

  @override
  Future<CatalogCategory> addCategory(CatalogKind kind, String name) async {
    _failIfTold();
    final added = CatalogCategory(id: 'c${_next++}', kind: kind, name: name);
    categories = [...categories, added];
    return added;
  }

  @override
  Future<void> renameCategory(String id, String name) async {
    _failIfTold();
    categories = [
      for (final category in categories)
        category.id == id
            ? CatalogCategory(id: id, kind: category.kind, name: name)
            : category,
    ];
  }

  @override
  Future<void> removeCategory(String id) async {
    _failIfTold();
    categories = [
      for (final category in categories)
        if (category.id != id) category,
    ];
  }
}

/// Los espacios y las máquinas de un centro, de mentira: dos cabinas y un láser.
class FakeResourcesGateway implements ResourcesGateway {
  /// Lo que hay al empezar; el catálogo de mentira ofrece esto mismo.
  static const sample = CenterResources(
    rooms: [
      CenterResource(id: 'r1', kind: ResourceKind.room, name: 'Cabina 1'),
      CenterResource(id: 'r2', kind: ResourceKind.room, name: 'Cabina 2'),
    ],
    equipment: [
      CenterResource(
        id: 'q1',
        kind: ResourceKind.equipment,
        name: 'Láser diodo',
      ),
    ],
  );

  /// Si no es `null`, lo próximo que se guarde falla así.
  SettingsFailure? failure;
  var _next = 10;
  List<CenterResource> all = [...sample.rooms, ...sample.equipment];

  List<String> namesOf(ResourceKind kind) => [
    for (final resource in all)
      if (resource.kind == kind) resource.name,
  ];

  void _failIfTold() {
    final failure = this.failure;
    if (failure != null) {
      this.failure = null;
      throw failure;
    }
  }

  @override
  Future<CenterResources> resources() async => CenterResources(
    rooms: [
      for (final resource in all)
        if (resource.kind == ResourceKind.room) resource,
    ],
    equipment: [
      for (final resource in all)
        if (resource.kind == ResourceKind.equipment) resource,
    ],
  );

  @override
  Future<void> add(ResourceKind kind, String name) async {
    _failIfTold();
    all = [...all, CenterResource(id: 'n${_next++}', kind: kind, name: name)];
  }

  @override
  Future<void> move(ResourceKind kind, String id, int step) async {
    _failIfTold();
    final same = [
      for (final resource in all)
        if (resource.kind == kind) resource,
    ];
    all = [
      ...all.where((resource) => resource.kind != kind),
      ...moved(same, same.indexWhere((resource) => resource.id == id), step),
    ];
  }

  @override
  Future<void> rename(ResourceKind kind, String id, String name) async {
    _failIfTold();
    all = [
      for (final resource in all)
        resource.id == id
            ? CenterResource(id: id, kind: kind, name: name)
            : resource,
    ];
  }

  @override
  Future<void> remove(ResourceKind kind, String id) async {
    _failIfTold();
    all = [
      for (final resource in all)
        if (resource.id != id) resource,
    ];
  }

  /// Los bloqueos apuntados. Hoy, en la sede, es viernes 20 de noviembre de 2026.
  List<ResourceBlock> blocksNow = const [];

  @override
  Future<ResourceBlocks> blocks() async =>
      ResourceBlocks(today: DateTime(2026, 11, 20), upcoming: blocksNow);

  @override
  Future<void> block(ResourceBlockData data) async {
    _failIfTold();
    blocksNow = [...blocksNow, ResourceBlock(id: 'b${_next++}', data: data)];
  }

  @override
  Future<void> unblock(String id) async {
    _failIfTold();
    blocksNow = [
      for (final block in blocksNow)
        if (block.id != id) block,
    ];
  }
}

/// Los documentos de un centro de mentira: una política en uso, un consentimiento que un
/// servicio pide, otro que aún es un borrador y el cuestionario de salud.
class FakeDocumentsGateway implements DocumentsGateway {
  /// Lo que dice cualquier texto de la biblioteca.
  static const libraryBody = 'Texto de la biblioteca para {{client.fullName}}.';

  /// Lo que pregunta cualquier cuestionario de la biblioteca.
  static const libraryQuestions = [
    TemplateQuestion(
      id: 'sun',
      text: '¿Ha tomado el sol?',
      kind: AnswerKind.yesNo,
      alertOn: [TemplateQuestion.yes],
    ),
  ];

  /// Si se pone, el siguiente cambio falla con él.
  SettingsFailure? failure;
  var _next = 10;

  List<LibraryText> library = const [
    LibraryText(id: 'l1', kind: TemplateKind.consent, name: 'Depilación láser'),
    LibraryText(id: 'l2', kind: TemplateKind.consent, name: 'Peeling químico'),
    LibraryText(
      id: 'l3',
      kind: TemplateKind.marketingConsent,
      name: 'Comunicaciones comerciales',
    ),
    LibraryText(
      id: 'l4',
      kind: TemplateKind.treatmentQuestions,
      name: 'Preguntas de láser',
    ),
  ];

  List<CenterTemplate> all = [
    CenterTemplate(
      id: 't1',
      kind: TemplateKind.privacyPolicy,
      name: 'Política de privacidad',
      active: true,
      libraryUpdate: false,
      current: TemplateVersion(
        number: 2,
        content: const TemplateContent(
          body: 'Tratamos sus datos en {{center.name}}.',
        ),
        publishedOn: DateTime(2026, 11, 12),
      ),
    ),
    CenterTemplate(
      id: 't2',
      kind: TemplateKind.consent,
      name: 'Depilación láser',
      active: true,
      libraryUpdate: true,
      current: TemplateVersion(
        number: 1,
        content: const TemplateContent(
          body: 'Yo, {{client.fullName}}, acepto el láser.',
        ),
        publishedOn: DateTime(2026, 10, 3),
      ),
    ),
    const CenterTemplate(
      id: 't3',
      kind: TemplateKind.consent,
      name: 'Microblading',
      active: true,
      libraryUpdate: false,
      draft: TemplateVersion(
        number: 1,
        content: TemplateContent(body: 'Borrador de microblading.'),
      ),
    ),
    CenterTemplate(
      id: 't4',
      kind: TemplateKind.healthQuestionnaire,
      name: 'Cuestionario de salud',
      active: true,
      libraryUpdate: false,
      current: TemplateVersion(
        number: 1,
        content: const TemplateContent(
          body: 'Sus respuestas nos ayudan.',
          questions: [
            TemplateQuestion(
              id: 'pregnancy',
              text: '¿Está embarazada?',
              kind: AnswerKind.yesNo,
              alertOn: [TemplateQuestion.yes],
              required: true,
            ),
            TemplateQuestion(
              id: 'allergies',
              text: '¿Tiene alguna alergia?',
              kind: AnswerKind.text,
            ),
          ],
        ),
        publishedOn: DateTime(2026, 11, 19),
      ),
    ),
  ];

  /// Los que un servicio pide: no se pueden dejar de usar.
  final needed = <String>{'t2'};

  CenterTemplate byId(String id) =>
      all.firstWhere((template) => template.id == id);

  void _failIfTold() {
    final failure = this.failure;
    if (failure != null) {
      this.failure = null;
      throw failure;
    }
  }

  void _replace(
    String id, {
    String? name,
    bool? active,
    bool? libraryUpdate,
    TemplateVersion? Function(CenterTemplate now)? current,
    TemplateVersion? Function(CenterTemplate now)? draft,
    int? Function(CenterTemplate now)? consentValidityMonths,
  }) => all = [
    for (final template in all)
      if (template.id == id)
        CenterTemplate(
          id: id,
          kind: template.kind,
          name: name ?? template.name,
          active: active ?? template.active,
          libraryUpdate: libraryUpdate ?? template.libraryUpdate,
          current: current == null ? template.current : current(template),
          draft: draft == null ? template.draft : draft(template),
          consentValidityMonths: consentValidityMonths == null
              ? template.consentValidityMonths
              : consentValidityMonths(template),
        )
      else
        template,
  ];

  String _add(TemplateKind kind, String name, TemplateContent content) {
    if (all.any(
      (template) =>
          template.kind == kind &&
          template.name.toLowerCase() == name.toLowerCase(),
    )) {
      throw const SettingsFailure(SettingsFailureReason.templateNameTaken);
    }
    final id = 't${_next++}';
    all = [
      ...all,
      CenterTemplate(
        id: id,
        kind: kind,
        name: name,
        active: true,
        libraryUpdate: false,
        draft: TemplateVersion(number: 1, content: content),
      ),
    ];
    return id;
  }

  /// Lo que trae un documento de la biblioteca de esa clase.
  static TemplateContent libraryContent(TemplateKind kind) => kind.questionnaire
      ? const TemplateContent(questions: libraryQuestions)
      : const TemplateContent(body: libraryBody);

  @override
  Future<CenterTemplates> templates() async =>
      CenterTemplates(all: all, library: library);

  @override
  Future<void> discard(String id) async {
    _failIfTold();
    all = [
      for (final template in all)
        if (template.id != id) template,
    ];
  }

  @override
  Future<void> discardDraft(String id) async {
    _failIfTold();
    _replace(id, draft: (_) => null);
  }

  @override
  Future<String> copy(String libraryId) async {
    _failIfTold();
    final text = library.firstWhere((text) => text.id == libraryId);
    return _add(text.kind, text.name, libraryContent(text.kind));
  }

  @override
  Future<String> create(
    TemplateKind kind,
    String name,
    TemplateContent content,
  ) async {
    _failIfTold();
    return _add(kind, name, content);
  }

  @override
  Future<void> saveDraft(String id, TemplateContent content) async {
    _failIfTold();
    _replace(
      id,
      draft: (now) => TemplateVersion(number: now.nextNumber, content: content),
    );
  }

  @override
  Future<void> publish(String id) async {
    _failIfTold();
    _replace(
      id,
      current: (now) => TemplateVersion(
        number: now.draft!.number,
        content: now.draft!.content,
        publishedOn: DateTime(2026, 11, 20),
      ),
      draft: (_) => null,
    );
  }

  @override
  Future<void> setConsentValidity(String id, int? months) async {
    _failIfTold();
    _replace(id, consentValidityMonths: (_) => months);
  }

  @override
  Future<void> update(
    String id, {
    required String name,
    required bool active,
  }) async {
    _failIfTold();
    if (!active && needed.contains(id)) {
      throw const SettingsFailure(SettingsFailureReason.templateInUse);
    }
    _replace(id, name: name, active: active);
  }

  @override
  Future<TemplateContent> adoptLibraryUpdate(String id) async {
    _failIfTold();
    final content = libraryContent(byId(id).kind);
    _replace(
      id,
      libraryUpdate: false,
      draft: (now) => TemplateVersion(number: now.nextNumber, content: content),
    );
    return content;
  }
}

/// Las plantillas de notas de un centro de mentira: la del láser, que un servicio tiene.
class FakeSessionNotesGateway implements SessionNotesGateway {
  /// Si se pone, el siguiente cambio falla con él.
  SettingsFailure? failure;
  var _next = 10;

  List<NoteTemplate> all = const [
    NoteTemplate(
      id: 'n1',
      active: true,
      data: NoteTemplateData(
        name: 'Sesión de láser',
        fields: [
          NoteField(
            label: 'Fototipo',
            kind: NoteFieldKind.select,
            options: ['I', 'II', 'III'],
            required: true,
          ),
          NoteField(label: 'Zona', kind: NoteFieldKind.text, required: true),
          NoteField(label: 'Potencia', kind: NoteFieldKind.number),
        ],
      ),
    ),
  ];

  /// Las que un servicio tiene: no se pueden dejar de usar.
  final needed = <String>{'n1'};

  void _failIfTold() {
    final failure = this.failure;
    if (failure != null) {
      this.failure = null;
      throw failure;
    }
  }

  @override
  Future<List<NoteTemplate>> templates() async => all;

  @override
  Future<String> create(NoteTemplateData data) async {
    _failIfTold();
    if (all.any((template) => template.data.name == data.name)) {
      throw const SettingsFailure(SettingsFailureReason.templateNameTaken);
    }
    final id = 'n${_next++}';
    all = [...all, NoteTemplate(id: id, data: data, active: true)];
    return id;
  }

  @override
  Future<void> update(
    String id,
    NoteTemplateData data, {
    required bool active,
  }) async {
    _failIfTold();
    if (!active && needed.contains(id)) {
      throw const SettingsFailure(SettingsFailureReason.templateInUse);
    }
    all = [
      for (final template in all)
        if (template.id == id)
          NoteTemplate(id: id, data: data, active: active)
        else
          template,
    ];
  }
}

/// Los motivos para saltarse un paso de un centro de mentira.
class FakeSkipReasonsGateway implements SkipReasonsGateway {
  var _next = 10;

  List<SkipReasonEntry> all = const [
    SkipReasonEntry(
      id: 's1',
      step: SkipStep.any,
      description: 'La clienta tenía prisa',
    ),
    SkipReasonEntry(
      id: 's2',
      step: SkipStep.healthQuestionnaire,
      description: 'Lo contestó en su visita anterior',
    ),
  ];

  void _requireFree(SkipStep step, String description, {String? except}) {
    if (all.any(
      (reason) =>
          reason.id != except &&
          reason.step == step &&
          reason.description == description,
    )) {
      throw const SettingsFailure(SettingsFailureReason.skipReasonTaken);
    }
  }

  @override
  Future<List<SkipReasonEntry>> reasons() async => all;

  @override
  Future<void> add(SkipStep step, String description) async {
    _requireFree(step, description);
    all = [
      ...all,
      SkipReasonEntry(id: 's${_next++}', step: step, description: description),
    ];
  }

  @override
  Future<void> rename(String id, String description) async {
    final step = all.firstWhere((reason) => reason.id == id).step;
    _requireFree(step, description, except: id);
    all = [
      for (final reason in all)
        if (reason.id == id)
          SkipReasonEntry(id: id, step: step, description: description)
        else
          reason,
    ];
  }

  @override
  Future<void> remove(String id) async {
    all = [
      for (final reason in all)
        if (reason.id != id) reason,
    ];
  }
}

/// Las reglas de citas de un centro de mentira: rejilla de 15 minutos, 24 horas para
/// cancelar, la regla por faltas apagada y sin datos, y recordatorios a las 10:00.
class FakeCenterRulesGateway implements CenterRulesGateway {
  /// Si se pone, el siguiente guardado falla con él.
  SettingsFailure? failure;

  BookingRules rules = const BookingRules(
    slotMinutes: 15,
    lateCancellationHours: 24,
    depositHoldHours: 48,
    noShowEnabled: false,
    noShow: NoShowRule(),
    remindersEnabled: true,
    reminderMinute: 10 * 60,
  );
  int months = 12;

  void _failIfTold() {
    final failure = this.failure;
    if (failure != null) {
      this.failure = null;
      throw failure;
    }
  }

  @override
  Future<BookingRules> bookingRules() async => rules;

  @override
  Future<BookingRules> saveBookingRules(BookingRules rules) async {
    _failIfTold();
    return this.rules = rules;
  }

  @override
  Future<int> questionnaireMonths() async => months;

  @override
  Future<int> saveQuestionnaireMonths(int months) async {
    _failIfTold();
    return this.months = months;
  }
}

/// Los mensajes del centro: los cinco que se envían, con el recordatorio de WhatsApp ya
/// escrito por el centro y los demás con el texto propuesto.
class FakeMessagesGateway implements MessagesGateway {
  /// Si se pone, el siguiente cambio falla con él.
  SettingsFailure? failure;

  /// El texto que la plataforma propone para el recordatorio de WhatsApp.
  static const proposedWhatsapp =
      'Hola, {{client.firstName}}. Te recordamos tu cita en {{center.name}} el '
      '{{date}} a las {{time}} ({{services}}). ¿Nos confirmas tu asistencia?';

  List<CenterMessage> messagesNow = const [
    CenterMessage(
      kind: MessageKind.appointmentReminder,
      channel: MessageChannel.email,
      text: MessageText(
        subject: 'Recordatorio de tu cita en {{center.name}}',
        body:
            'Hola, {{client.firstName}}:\n\nTe recordamos tu cita el {{date}} '
            'a las {{time}}.\n\nServicios: {{services}}.',
      ),
      custom: false,
    ),
    CenterMessage(
      kind: MessageKind.appointmentReminder,
      channel: MessageChannel.whatsapp,
      text: MessageText(
        body: 'Hola, {{client.firstName}}. Te esperamos el {{date}} a las {{time}}.',
      ),
      custom: true,
    ),
    CenterMessage(
      kind: MessageKind.rescheduleNotice,
      channel: MessageChannel.whatsapp,
      text: MessageText(
        body:
            'Hola, {{client.firstName}}. Ahora es el {{date}} a las {{time}}.',
      ),
      custom: false,
    ),
    CenterMessage(
      kind: MessageKind.rescheduleNotice,
      channel: MessageChannel.email,
      text: MessageText(
        subject: 'Tu cita en {{center.name}} ha cambiado',
        body: 'Hola, {{client.firstName}}:\n\nAhora es el {{date}} a las {{time}}.',
      ),
      custom: false,
    ),
    CenterMessage(
      kind: MessageKind.receiptDelivery,
      channel: MessageChannel.email,
      text: MessageText(
        subject: 'Tu comprobante de {{center.name}}',
        body: 'Hola, {{client.firstName}}:\n\nTe enviamos el detalle de tu compra del {{date}}.',
      ),
      custom: false,
    ),
    CenterMessage(
      kind: MessageKind.signedDocument,
      channel: MessageChannel.email,
      text: MessageText(
        subject: 'Tu documento firmado en {{center.name}}',
        body: 'Hola, {{client.firstName}}:\n\nTe enviamos una copia de lo que firmaste el {{date}}.',
      ),
      custom: false,
    ),
  ];

  /// Lo último que se ha guardado.
  (MessageKind, MessageChannel, MessageText)? saved;

  void _failIfTold() {
    final failure = this.failure;
    if (failure != null) {
      this.failure = null;
      throw failure;
    }
  }

  void _put(
    MessageKind kind,
    MessageChannel channel,
    MessageText text, {
    required bool custom,
  }) {
    messagesNow = [
      for (final message in messagesNow)
        message.kind == kind && message.channel == channel
            ? CenterMessage(
                kind: kind,
                channel: channel,
                text: text,
                custom: custom,
              )
            : message,
    ];
  }

  @override
  Future<List<CenterMessage>> messages() async => messagesNow;

  @override
  Future<void> save(
    MessageKind kind,
    MessageChannel channel,
    MessageText text,
  ) async {
    _failIfTold();
    saved = (kind, channel, text);
    _put(kind, channel, text, custom: true);
  }

  @override
  Future<void> reset(MessageKind kind, MessageChannel channel) async {
    _failIfTold();
    _put(
      kind,
      channel,
      const MessageText(body: proposedWhatsapp),
      custom: false,
    );
  }
}

/// Los dispositivos del centro: la tablet que se está usando, otra que lleva días sin
/// usarse, un ordenador y una tablet que ya perdió el acceso.
class FakeDevicesGateway implements DevicesGateway {
  /// Si se pone, el siguiente cambio falla con él.
  SettingsFailure? failure;

  /// Lo que se ha desvinculado, en orden.
  final unlinked = <String>[];

  /// Los bloqueos de la pantalla guardados, en orden.
  final screenLocks = <ScreenLock>[];

  @override
  Future<void> saveScreenLock(ScreenLock lock) async {
    final failure = this.failure;
    if (failure != null) {
      this.failure = null;
      throw failure;
    }
    screenLocks.add(lock);
  }

  static CenterDevice _device(
    String id,
    String name, {
    DeviceKind kind = DeviceKind.tablet,
    required DateTime linkedAt,
    DateTime? lastUsedAt,
    DateTime? unlinkedAt,
    bool current = false,
  }) => CenterDevice(
    id: id,
    name: name,
    kind: kind,
    linkedAt: linkedAt,
    lastUsedAt: lastUsedAt,
    unlinkedAt: unlinkedAt,
    linked: unlinkedAt == null,
    current: current,
  );

  late List<CenterDevice> devicesNow = () {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return [
      _device(
        'd3',
        'Ordenador del despacho',
        kind: DeviceKind.web,
        linkedAt: DateTime(2026, 9, 20),
        lastUsedAt: today.subtract(const Duration(hours: 15)),
      ),
      _device(
        'd2',
        'Tablet de cabina',
        linkedAt: DateTime(2026, 10, 12),
        lastUsedAt: DateTime(2026, 11, 8, 17, 30),
      ),
      _device(
        'd1',
        'Tablet de recepción',
        linkedAt: DateTime(2026, 11, 3),
        lastUsedAt: today.add(const Duration(minutes: 5)),
        current: true,
      ),
      _device(
        'd0',
        'Tablet antigua',
        linkedAt: DateTime(2026, 1, 10),
        lastUsedAt: DateTime(2026, 8, 30),
        unlinkedAt: DateTime(2026, 9, 2),
      ),
    ];
  }();

  /// Como el servidor: un dispositivo que ha perdido el acceso ya no puede leer la lista.
  @override
  Future<CenterDevices> devices() async {
    if (devicesNow.any((device) => device.current && !device.linked)) {
      throw const SettingsFailure(SettingsFailureReason.unexpected);
    }
    return CenterDevices(devicesNow);
  }

  @override
  Future<void> unlink(String id) async {
    final failure = this.failure;
    if (failure != null) {
      this.failure = null;
      throw failure;
    }
    unlinked.add(id);
    devicesNow = [
      for (final device in devicesNow)
        device.id == id
            ? _device(
                device.id,
                device.name,
                kind: device.kind,
                linkedAt: device.linkedAt,
                lastUsedAt: device.lastUsedAt,
                unlinkedAt: DateTime.now(),
                current: device.current,
              )
            : device,
    ];
  }
}

/// Las copias de datos del centro: una lista para guardar, una de una ficha, una que no
/// se pudo preparar y una que ya caducó. La que se pide queda preparándose hasta que la
/// prueba dice que está lista.
class FakeDataExportsGateway implements DataExportsGateway {
  /// Si se pone, lo siguiente que se haga falla con él.
  SettingsFailure? failure;

  /// Las copias que se han descargado, y los ficheros temporales que se han borrado.
  final fetched = <String>[];
  final discarded = <String>[];

  /// Cuántas veces se ha leído la lista.
  int reads = 0;

  static DataExport _export(
    String id, {
    bool wholeCenter = true,
    String? clientName,
    DataExportStatus status = DataExportStatus.ready,
    int sizeBytes = 0,
    required DateTime requestedAt,
    DateTime? availableUntil,
  }) => DataExport(
    id: id,
    wholeCenter: wholeCenter,
    clientName: clientName,
    status: status,
    fileName: 'exportacion-$id.zip',
    sizeBytes: sizeBytes,
    requestedBy: 'Valeria Quispe',
    requestedAt: requestedAt,
    availableUntil: availableUntil,
  );

  List<DataExport> exportsNow = [
    _export(
      'e4',
      sizeBytes: 13002342,
      requestedAt: DateTime(2026, 11, 15, 18, 20),
      availableUntil: DateTime(2026, 11, 22, 18, 21),
    ),
    _export(
      'e3',
      wholeCenter: false,
      clientName: 'Ana Torres',
      sizeBytes: 85000,
      requestedAt: DateTime(2026, 11, 14, 11, 5),
      availableUntil: DateTime(2026, 11, 21, 11, 5),
    ),
    _export(
      'e2',
      status: DataExportStatus.failed,
      requestedAt: DateTime(2026, 11, 13, 9),
    ),
    _export(
      'e1',
      status: DataExportStatus.expired,
      sizeBytes: 9000000,
      requestedAt: DateTime(2026, 11, 2, 9),
      availableUntil: DateTime(2026, 11, 9, 9),
    ),
  ];

  void _failIfTold() {
    final failure = this.failure;
    if (failure != null) {
      this.failure = null;
      throw failure;
    }
  }

  /// La que se estaba preparando ya está lista.
  void finishPreparing() {
    exportsNow = [
      for (final export in exportsNow)
        export.status == DataExportStatus.preparing
            ? _export(
                export.id,
                sizeBytes: 2048,
                requestedAt: export.requestedAt,
                availableUntil: export.requestedAt.add(const Duration(days: 7)),
              )
            : export,
    ];
  }

  @override
  Future<DataExports> exports() async {
    reads++;
    return DataExports(exportsNow);
  }

  @override
  Future<void> requestCenterExport() async {
    _failIfTold();
    exportsNow = [
      _export(
        'e${exportsNow.length + 1}',
        status: DataExportStatus.preparing,
        requestedAt: DateTime.now(),
      ),
      ...exportsNow,
    ];
  }

  @override
  Future<String> fetch(
    DataExport export, {
    required void Function(double? fraction) onProgress,
  }) async {
    _failIfTold();
    onProgress(0.5);
    onProgress(1);
    fetched.add(export.id);
    return '/tmp/${export.fileName}';
  }

  @override
  Future<void> discard(String path) async => discarded.add(path);
}

/// La puesta en marcha de un centro que ya da citas: le faltan sus datos fiscales, repasar
/// la caja, decidir si importa clientas y fijar la tablet. El catálogo base le propone
/// tres servicios, uno de los cuales ya tiene.
class FakeSetupGateway implements SetupGateway {
  /// Si se pone, el siguiente cambio falla con él.
  SettingsFailure? failure;

  /// El centro ya puede dar citas.
  bool ready = true;

  /// Lo último que se ha adoptado del catálogo base.
  BaseCatalogChoice? adopted;

  final _status = <SetupStep, SetupStatus>{
    for (final step in SetupStep.values) step: SetupStatus.done,
    SetupStep.businessData: SetupStatus.pending,
    SetupStep.cash: SetupStatus.pending,
  };

  static const _minimum = {
    SetupStep.openingHours,
    SetupStep.resources,
    SetupStep.catalog,
    SetupStep.team,
  };
  static const _manual = {SetupStep.cash};
  static const _skippable = {SetupStep.documents};

  List<BaseService> baseNow = const [
    BaseService(
      id: 'b1',
      category: 'Faciales',
      name: 'Limpieza facial',
      durationMinutes: 60,
    ),
    BaseService(
      id: 'b2',
      category: 'Faciales',
      name: 'Hidratación facial',
      durationMinutes: 45,
    ),
    BaseService(
      id: 'b3',
      category: 'Corporales',
      name: 'Masaje relajante',
      durationMinutes: 60,
    ),
  ];

  /// Deja un paso sin hacer, como en un centro que aún no lo ha configurado.
  void leavePending(SetupStep step) => _status[step] = SetupStatus.pending;

  void _failIfTold() {
    final failure = this.failure;
    if (failure != null) {
      this.failure = null;
      throw failure;
    }
  }

  @override
  Future<SetupProgress> progress() async {
    final resolved = _status.values
        .where((status) => status != SetupStatus.pending)
        .length;
    return SetupProgress(
      steps: [
        for (final step in SetupStep.values)
          SetupStepState(
            step: step,
            status: _status[step]!,
            minimum: _minimum.contains(step),
            manual: _manual.contains(step),
            skippable: _skippable.contains(step),
          ),
      ],
      percent: (resolved * 100 / SetupStep.values.length).round(),
      readyToBook: ready,
    );
  }

  @override
  Future<void> mark(SetupStep step, SetupStatus status) async {
    _failIfTold();
    _status[step] = status;
  }

  @override
  Future<List<BaseService>> baseCatalog() async => baseNow;

  @override
  Future<int> adopt(BaseCatalogChoice choice) async {
    _failIfTold();
    adopted = choice;
    return choice.prices.length;
  }
}

/// La importación de fichas: lo que se sube se lee como [preview], y al confirmar se crean
/// las que valen y, si se pide, las que parecen repetidas.
class FakeClientImportGateway implements ClientImportGateway {
  /// Si se pone, lo siguiente que se haga falla con él.
  SettingsFailure? failure;

  /// Las plantillas descargadas y los ficheros temporales borrados.
  int templates = 0;
  final discarded = <String>[];

  /// Lo que se ha subido, y con qué se ha confirmado.
  final uploaded = <(String, int)>[];
  final confirmed = <(String, bool)>[];

  /// Cómo se lee el archivo que se suba.
  ClientImportPreview preview = const ClientImportPreview(
    id: 'imp-1',
    fileName: 'clientas.xlsx',
    rows: [
      ImportRow(
        number: 2,
        status: ImportRowStatus.valid,
        name: 'Luz Vega',
        phone: '+51911222333',
      ),
      ImportRow(
        number: 3,
        status: ImportRowStatus.duplicate,
        name: 'Ana Torres',
        phone: '+51987654321',
        duplicateOfName: 'Ana Torres',
      ),
      ImportRow(
        number: 4,
        status: ImportRowStatus.invalid,
        name: 'Rosa Quispe',
        problems: ['Falta el teléfono'],
      ),
      ImportRow(
        number: 5,
        status: ImportRowStatus.duplicate,
        name: 'Luz Vega',
        phone: '+51911222333',
        duplicateOfRow: 2,
      ),
      ImportRow(
        number: 6,
        status: ImportRowStatus.valid,
        name: 'Carmen Soto',
        phone: '+51955111222',
      ),
    ],
  );

  void _failIfTold() {
    final told = failure;
    if (told != null) {
      failure = null;
      throw told;
    }
  }

  @override
  Future<String> fetchTemplate() async {
    _failIfTold();
    templates++;
    return '/tmp/plantilla-$templates.xlsx';
  }

  @override
  Future<void> discard(String path) async => discarded.add(path);

  @override
  Future<ClientImportPreview> upload({
    required String fileName,
    required Uint8List content,
  }) async {
    _failIfTold();
    uploaded.add((fileName, content.length));
    return preview;
  }

  @override
  Future<int> confirm(
    String importId, {
    required bool includeDuplicates,
  }) async {
    _failIfTold();
    confirmed.add((importId, includeDuplicates));
    return preview.importable(withDuplicates: includeDuplicates);
  }
}

/// Los informes y el registro de accesos: hoy es miércoles 18 de noviembre de 2026.
class FakeReportsGateway implements ReportsGateway {
  /// Si se pone, lo siguiente que se haga falla con él.
  SettingsFailure? failure;

  /// El centro no ha tenido movimiento: todo a cero y las tablas vacías.
  bool quiet = false;

  /// Los informes pedidos, las descargas y los ficheros temporales borrados.
  final asked = <ReportQuery>[];
  final exported = <ReportQuery>[];
  final discarded = <String>[];

  /// Las páginas de accesos que se han pedido.
  final accessPages = <int>[];

  void _failIfTold() {
    final told = failure;
    if (told != null) {
      failure = null;
      throw told;
    }
  }

  @override
  Future<DateTime> today() async => DateTime(2026, 11, 18);

  @override
  Future<Report> report(ReportQuery query) async {
    _failIfTold();
    asked.add(query);
    return Report(
      currency: 'PEN',
      // Como el servidor: una semana o un mes, con los mismos días del anterior.
      previousFrom: switch (query.span) {
        ReportSpan.month => DateTime(
          query.from.year,
          query.from.month - 1,
          query.from.day,
        ),
        _ => DateTime(query.from.year, query.from.month, query.from.day - 7),
      },
      previousTo: switch (query.span) {
        ReportSpan.month => DateTime(
          query.to.year,
          query.to.month - 1,
          query.to.day,
        ),
        _ => DateTime(query.to.year, query.to.month, query.to.day - 7),
      },
      metrics: quiet
          ? const [
              ReportMetric(
                label: 'Facturación neta',
                unit: ReportUnit.money,
                value: 0,
                previous: 0,
                headline: true,
              ),
              ReportMetric(
                label: 'Descuentos',
                unit: ReportUnit.money,
                value: 0,
                previous: 0,
              ),
            ]
          : query.block == ReportBlock.sales
          ? const [
              ReportMetric(
                label: 'Facturación neta',
                unit: ReportUnit.money,
                value: 4250,
                previous: 3900.5,
                headline: true,
              ),
              ReportMetric(
                label: 'Ventas',
                unit: ReportUnit.count,
                value: 61,
                previous: 58,
                headline: true,
              ),
              ReportMetric(
                label: 'Descuentos',
                unit: ReportUnit.money,
                value: 120,
                previous: 150,
              ),
            ]
          : const [
              ReportMetric(
                label: 'Ocupación',
                unit: ReportUnit.percent,
                value: 72.5,
                previous: 68,
                headline: true,
              ),
              ReportMetric(
                label: 'Horas con cita',
                unit: ReportUnit.hours,
                value: 96,
                previous: 90.5,
              ),
            ],
      tables: [
        if (!quiet)
          ReportTable(
            title: 'Por método de pago',
            columns: const [
              (label: 'Método', unit: ReportUnit.text),
              (label: 'Ventas', unit: ReportUnit.count),
              (label: 'Importe', unit: ReportUnit.money),
            ],
            rows: [
              const ['Efectivo', 20, 1800.0],
              const ['Yape', 15, null],
              for (var index = 0; index < 13; index++)
                ['Método $index', 1, 10.0],
            ],
          ),
        const ReportTable(
          title: 'Por categoría',
          columns: [(label: 'Categoría', unit: ReportUnit.text)],
          rows: [],
        ),
      ],
    );
  }

  @override
  Future<String> fetchExport(ReportQuery query) async {
    _failIfTold();
    exported.add(query);
    return '/tmp/informe-${exported.length}.xlsx';
  }

  @override
  Future<void> discard(String path) async => discarded.add(path);

  @override
  Future<ClinicalAccessPage> clinicalAccesses({required int page}) async {
    _failIfTold();
    accessPages.add(page);
    return page == 0
        ? ClinicalAccessPage(
            accesses: [
              ClinicalAccess(
                id: 'a1',
                resource: ClinicalResource.record,
                at: DateTime.now().subtract(const Duration(minutes: 5)),
                employeeName: 'Carla Rojas',
                clientName: 'Camila Paredes Ríos',
              ),
              ClinicalAccess(
                id: 'a2',
                resource: ClinicalResource.photo,
                at: DateTime.now().subtract(const Duration(days: 3)),
                employeeName: 'Marta Díaz',
              ),
            ],
            hasMore: true,
          )
        : ClinicalAccessPage(
            accesses: [
              ClinicalAccess(
                id: 'a3',
                resource: ClinicalResource.note,
                at: DateTime.now().subtract(const Duration(days: 40)),
                clientName: 'Ana Torres',
              ),
            ],
            hasMore: false,
          );
  }

  /// Los tramos del registro de actividad que se han pedido.
  final activityPages = <int>[];

  /// Desde cuándo se ha pedido cada vez.
  final activitySince = <DateTime?>[];

  /// De quién se ha pedido cada vez; `null`, de todo el equipo.
  final activityOf = <String?>[];

  @override
  Future<ActivityPage> activity({
    required int page,
    DateTime? since,
    String? employeeId,
  }) async {
    activitySince.add(since);
    activityOf.add(employeeId);
    _failIfTold();
    activityPages.add(page);
    return page == 0
        ? ActivityPage(
            entries: [
              ActivityEntry(
                id: 'r1',
                at: DateTime.now().subtract(const Duration(minutes: 5)),
                actor: ActivityActor.employee,
                actorName: 'Valeria Quispe',
                action: 'CASH_SESSION_CLOSED',
              ),
              ActivityEntry(
                id: 'r2',
                at: DateTime.now().subtract(const Duration(days: 2)),
                actor: ActivityActor.platform,
                action: 'CENTER_MODULES_CHANGED',
              ),
            ],
            hasMore: true,
          )
        : ActivityPage(
            entries: [
              ActivityEntry(
                id: 'r3',
                at: DateTime.now().subtract(const Duration(days: 40)),
                actor: ActivityActor.employee,
                // Alguien que ya no está, y algo que esta versión de la app no conoce.
                action: 'ALGO_NUEVO',
              ),
            ],
            hasMore: false,
          );
  }
}
