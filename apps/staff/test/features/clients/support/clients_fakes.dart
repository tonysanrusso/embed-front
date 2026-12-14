import 'dart:convert';
import 'dart:typed_data';

import 'package:embed_staff/features/clients/domain/model/client_attendance.dart';
import 'package:embed_staff/features/clients/domain/model/client_visits.dart';
import 'package:embed_staff/features/clients/domain/model/client_authorization.dart';
import 'package:embed_staff/features/clients/domain/model/client_credit.dart';
import 'package:embed_staff/features/clients/domain/model/client_document_type.dart';
import 'package:embed_staff/features/clients/domain/model/client_draft.dart';
import 'package:embed_staff/features/clients/domain/model/client_list_item.dart';
import 'package:embed_staff/features/clients/domain/model/client_page.dart';
import 'package:embed_staff/features/clients/domain/model/client_profile.dart';
import 'package:embed_staff/features/clients/domain/model/client_tag.dart';
import 'package:embed_staff/features/clients/domain/model/clinical_record.dart';
import 'package:embed_staff/features/clients/domain/model/clients_failure.dart';
import 'package:embed_staff/features/clients/domain/port/clients_gateway.dart';

/// Un servidor de mentira con cinco clientas, que entrega de dos en dos. Camila tiene la
/// ficha completa, una alerta y una falta; a Mariana le faltan datos.
class FakeClientsGateway implements ClientsGateway {
  static const pageSize = 2;

  static const camila = ClientListItem(
    id: 'camila',
    fullName: 'Camila Paredes Ríos',
    phone: '+51987654321',
    document: '45678912',
    fullRegistration: true,
  );
  static const mariana = ClientListItem(
    id: 'mariana',
    fullName: 'Mariana Paredes Luna',
    phone: '+51955120334',
    fullRegistration: false,
  );

  final clients = <ClientListItem>[
    ClientListItem(
      id: 'ana',
      fullName: 'Ana Torres',
      phone: '+51911111111',
      fullRegistration: true,
      lastVisit: DateTime(2025, 11, 3, 10),
      nextAppointment: DateTime(2026, 11, 26, 10),
    ),
    camila,
    ClientListItem(
      id: 'daniela',
      fullName: 'Daniela Huamán',
      phone: '+51922222222',
      fullRegistration: true,
      lastVisit: DateTime(2025, 10, 20, 16),
    ),
    mariana,
    const ClientListItem(
      id: 'rocio',
      fullName: 'Rocío Paredes Vega',
      phone: '+51944781206',
      fullRegistration: true,
    ),
  ];

  /// Lo que se ha buscado, con su tramo, en orden.
  final searches = <({String text, int page})>[];

  /// Lo que falla la siguiente petición, si se pone.
  ClientsFailure? failure;

  /// Lo que se ha guardado, en orden: altas (sin identificador) y rectificaciones.
  final saved = <({String? id, ClientDraft draft})>[];

  /// Las fechas de nacimiento guardadas desde el formulario, por clienta.
  final births = <String, DateTime>{};

  static const _tagNames = {
    'sensible': 'Piel sensible',
    'vip': 'VIP',
    'tardes': 'Prefiere tardes',
  };

  /// Las etiquetas de cada clienta. Camila tiene una que el centro ya no ofrece.
  final tagsOf = <String, Set<String>>{
    'camila': {'sensible'},
  };

  /// El saldo a favor de Camila.
  double camilaCredit = 40;

  /// Las etiquetas del centro. «Piel sensible» ya no se ofrece.
  final centerTags = <ClientTag>[
    const ClientTag(id: 'sensible', name: 'Piel sensible', active: false),
    const ClientTag(id: 'vip', name: 'VIP', color: 0xFFC9A227),
    const ClientTag(id: 'tardes', name: 'Prefiere tardes'),
  ];

  @override
  Future<List<ClientTag>> tags() async {
    _failIfAsked();
    return [...centerTags];
  }

  @override
  Future<ClientTag> createTag({required String name, int? color}) async {
    _failIfAsked();
    if (centerTags.any((tag) => tag.name.toLowerCase() == name.toLowerCase())) {
      throw const ClientsFailure(ClientsFailureReason.tagNameTaken);
    }
    final tag = ClientTag(
      id: 'nueva-etiqueta-${centerTags.length}',
      name: name,
      color: color,
    );
    centerTags.add(tag);
    return tag;
  }

  /// Los cambios hechos a las etiquetas, en orden.
  final tagUpdates = <ClientTag>[];

  @override
  Future<void> updateTag(ClientTag tag) async {
    _failIfAsked();
    tagUpdates.add(tag);
    centerTags[centerTags.indexWhere((other) => other.id == tag.id)] = tag;
  }

  /// Lo que se le ha devuelto en dinero, y con qué.
  final creditRefunds = <({String clientId, double amount, String methodId})>[];

  /// Camila tiene saldo de un adelanto, del que ya gastó una parte en una venta.
  @override
  Future<ClientCredit> credit(String clientId) async {
    _failIfAsked();
    return clientId == camila.id
        ? ClientCredit(
            balance: camilaCredit,
            movements: [
              for (final refund in creditRefunds.reversed)
                CreditMovement(
                  origin: CreditOrigin.cashRefund,
                  amount: -refund.amount,
                  at: DateTime(2026, 11, 19, 12),
                ),
              CreditMovement(
                origin: CreditOrigin.saleUse,
                amount: -10,
                at: DateTime(2026, 11, 12, 10),
              ),
              CreditMovement(
                origin: CreditOrigin.deposit,
                amount: 50,
                at: DateTime(2026, 11, 5, 9),
              ),
            ],
          )
        : const ClientCredit(balance: 0, movements: []);
  }

  @override
  Future<List<RefundMethod>> refundMethods() async => const [
    RefundMethod(id: 'efectivo', name: 'Efectivo'),
    RefundMethod(id: 'yape', name: 'Yape'),
  ];

  @override
  Future<void> refundCredit(
    String clientId, {
    required double amount,
    required String methodId,
  }) async {
    _failIfAsked();
    creditRefunds.add((clientId: clientId, amount: amount, methodId: methodId));
    camilaCredit -= amount;
  }

  @override
  Future<List<ClientDocumentType>> documentTypes() async => const [
    ClientDocumentType(code: 'DNI', name: 'DNI', digitsOnly: true),
    ClientDocumentType(
      code: 'CE',
      name: 'Carné de extranjería',
      digitsOnly: false,
    ),
  ];

  @override
  Future<List<ClientListItem>> duplicates(String phone) async =>
      clients.where((client) => client.phone == phone).toList();

  @override
  Future<String> register(ClientDraft draft) async {
    _failIfAsked();
    final id = 'nueva-${saved.length + 1}';
    saved.add((id: null, draft: draft));
    _store(id, draft);
    return id;
  }

  @override
  Future<void> update(String clientId, ClientDraft draft) async {
    _failIfAsked();
    saved.add((id: clientId, draft: draft));
    clients.removeWhere((client) => client.id == clientId);
    _store(clientId, draft);
  }

  /// Las fichas de las que se ha pedido el archivo.
  final exportsRequested = <String>[];

  @override
  Future<void> requestExport(String clientId) async {
    _failIfAsked();
    exportsRequested.add(clientId);
  }

  /// Las fusiones hechas: cuál se conservó y cuál se absorbió.
  final merges = <({String keepId, String duplicateId})>[];

  @override
  Future<void> merge({
    required String keepId,
    required String duplicateId,
  }) async {
    _failIfAsked();
    merges.add((keepId: keepId, duplicateId: duplicateId));
    clients.removeWhere((client) => client.id == duplicateId);
  }

  /// Las fichas cuyos datos se han suprimido.
  final suppressed = <String>[];

  @override
  Future<void> suppress(String clientId) async {
    _failIfAsked();
    suppressed.add(clientId);
    clients.removeWhere((client) => client.id == clientId);
  }

  /// Deja la clienta en la lista con lo guardado, en su sitio por nombre.
  void _store(String id, ClientDraft draft) {
    tagsOf[id] = draft.tagIds;
    final birthDate = draft.birthDate;
    if (birthDate != null) {
      births[id] = birthDate;
    }
    clients
      ..add(
        ClientListItem(
          id: id,
          fullName: draft.fullName,
          phone: draft.phone,
          document: draft.documentNumber,
          fullRegistration: draft.documentNumber != null && birthDate != null,
        ),
      )
      ..sort((a, b) => a.fullName.compareTo(b.fullName));
  }

  /// Las alertas de Camila; `null` si no tiene.
  List<ClinicalAlert>? camilaAlerts = const [
    ClinicalAlert(
      id: 'alerta-latex',
      kind: AlertKind.allergy,
      description: 'Alergia al látex',
    ),
    ClinicalAlert(
      id: 'alerta-cuestionario',
      kind: AlertKind.questionnaire,
      description: 'Toma isotretinoína',
    ),
  ];

  /// Las pruebas de alergia anotadas desde la app.
  final allergyTests = <AllergyTest>[];

  @override
  Future<void> addAlert(
    String clientId, {
    required AlertKind kind,
    required String description,
  }) async {
    _failIfAsked();
    camilaAlerts = [
      ...?camilaAlerts,
      ClinicalAlert(id: 'alerta-nueva', kind: kind, description: description),
    ];
  }

  @override
  Future<void> removeAlert(String alertId) async {
    _failIfAsked();
    camilaAlerts = [
      for (final alert in camilaAlerts ?? const <ClinicalAlert>[])
        if (alert.id != alertId) alert,
    ];
  }

  @override
  Future<void> addAllergyTest(String clientId, AllergyTest test) async {
    _failIfAsked();
    allergyTests.add(test);
  }

  /// Las citas de Camila: dos por delante y siete anteriores.
  static final camilaUpcoming = [
    ClientVisit(
      appointmentId: 'cita-proxima',
      startsAt: DateTime(DateTime.now().year, 11, 26, 10),
      ahead: true,
      state: VisitState.reserved,
      total: 120,
      services: const [
        VisitService(
          lineId: 'linea-proxima',
          name: 'Limpieza facial profunda',
          professionalName: 'Carla Rojas',
        ),
      ],
    ),
    ClientVisit(
      appointmentId: 'cita-adelanto',
      startsAt: DateTime(DateTime.now().year, 12, 9, 16, 30),
      ahead: true,
      state: VisitState.awaitingDeposit,
      total: 380,
      services: const [
        VisitService(
          lineId: 'linea-adelanto',
          name: 'Depilación láser · Piernas completas',
          professionalName: 'Lucía Fernández',
        ),
      ],
    ),
  ];
  static final camilaHistory = [
    ClientVisit(
      appointmentId: 'cita-ultima',
      startsAt: DateTime(2025, 11, 3, 10),
      state: VisitState.attended,
      total: 165,
      services: const [
        VisitService(
          lineId: 'linea-ultima-1',
          name: 'Limpieza facial profunda',
          professionalName: 'Carla Rojas',
        ),
        VisitService(
          lineId: 'linea-ultima-2',
          name: 'Manicura',
          professionalName: 'Marta Díaz',
          performed: false,
          notPerformedReason: 'Tenía prisa',
        ),
      ],
    ),
    ClientVisit(
      appointmentId: 'cita-falta',
      startsAt: DateTime(2025, 10, 20, 12),
      state: VisitState.noShow,
      closedByName: 'Lucía Vega',
      closedAt: DateTime(2025, 10, 20, 12, 40),
      total: 45,
      services: const [
        VisitService(
          lineId: 'linea-falta',
          name: 'Manicura',
          professionalName: 'Marta Díaz',
        ),
      ],
    ),
    ClientVisit(
      appointmentId: 'cita-cancelada',
      startsAt: DateTime(2025, 10, 6, 9),
      state: VisitState.cancelledByCenter,
      cancellationReason: 'Marta está enferma',
      closedByName: 'Lucía Vega',
      closedAt: DateTime(2025, 10, 5, 9, 12),
      total: 90,
      services: const [
        VisitService(
          lineId: 'linea-cancelada',
          name: 'Peeling suave',
          professionalName: 'Carla Rojas',
        ),
      ],
    ),
    ClientVisit(
      appointmentId: 'cita-sin-cerrar',
      startsAt: DateTime(2025, 9, 15, 9),
      state: VisitState.reserved,
      total: 90,
      services: const [
        VisitService(
          lineId: 'linea-sin-cerrar',
          name: 'Peeling suave',
          professionalName: 'Carla Rojas',
        ),
      ],
    ),
    ClientVisit(
      appointmentId: 'cita-sin-hacer',
      startsAt: DateTime(2025, 9, 1, 9),
      state: VisitState.notPerformed,
      closedByName: 'Carla Rojas',
      closedAt: DateTime(2025, 9, 1, 9, 20),
      total: 0,
      services: const [
        VisitService(
          lineId: 'linea-sin-hacer',
          name: 'Peeling suave',
          professionalName: 'Carla Rojas',
          performed: false,
          notPerformedReason: 'Contraindicación',
        ),
      ],
    ),
    for (var month = 8; month >= 6; month--)
      ClientVisit(
        appointmentId: 'cita-$month',
        startsAt: DateTime(2025, month, 2, 11),
        state: VisitState.attended,
        total: 50,
        services: [
          VisitService(
            lineId: 'linea-$month',
            name: 'Pedicura',
            professionalName: 'Marta Díaz',
          ),
        ],
      ),
  ];

  /// Las citas de Camila de las que hay algo en su ficha clínica: sus sesiones de láser.
  /// No están entre las primeras de su historial: se llega a ellas desde sus fotos o
  /// desde lo que firmó.
  static final camilaSessions = [
    ClientVisit(
      appointmentId: 'cita-19',
      startsAt: DateTime(2026, 11, 19, 15, 30),
      state: VisitState.attended,
      total: 180,
      services: const [
        VisitService(
          lineId: 'linea-19',
          name: 'Depilación láser axilas',
          professionalName: 'Lucía Fernández',
        ),
        VisitService(
          lineId: 'linea-19-cejas',
          name: 'Diseño de cejas',
          professionalName: 'Marta Díaz',
        ),
      ],
    ),
    ClientVisit(
      appointmentId: 'cita-12',
      startsAt: DateTime(2026, 11, 12, 15, 30),
      state: VisitState.attended,
      total: 150,
      services: const [
        VisitService(
          lineId: 'linea-12',
          name: 'Depilación láser axilas',
          professionalName: 'Lucía Fernández',
        ),
      ],
    ),
  ];

  /// Las citas de las que se ha pedido el detalle, en orden.
  final visitsOpened = <String>[];

  /// El consentimiento de otro día que cubrió el primer servicio de su última cita, si la
  /// prueba lo pone: por él no firmó entonces.
  ({String documentId, DateTime signedOn})? lastVisitCover;

  @override
  Future<ClientVisit> visit(String clientId, String appointmentId) async {
    _failIfAsked();
    visitsOpened.add(appointmentId);
    final found = [
      ...camilaUpcoming,
      ...camilaHistory,
      ...camilaSessions,
    ].firstWhere((visit) => visit.appointmentId == appointmentId);
    final cover = lastVisitCover;
    if (cover == null || appointmentId != 'cita-ultima') {
      return found;
    }
    final first = found.services.first;
    return ClientVisit(
      appointmentId: found.appointmentId,
      startsAt: found.startsAt,
      state: found.state,
      total: found.total,
      services: [
        VisitService(
          lineId: first.lineId,
          name: first.name,
          professionalName: first.professionalName,
          coveringConsent: cover,
        ),
        ...found.services.skip(1),
      ],
    );
  }

  /// Las citas de las que se ha pedido el cobro, en orden.
  final salesAsked = <String>[];

  @override
  Future<List<VisitSale>> visitSales(String appointmentId) async {
    salesAsked.add(appointmentId);
    return switch (appointmentId) {
      // Con su adelanto; los dos pidieron boleta.
      'cita-19' => const [
        VisitSale(
          number: 58,
          deposit: false,
          voided: false,
          total: 130,
          paymentMethods: ['Yape', 'Efectivo'],
          soldByName: 'Rita Paz',
          documentName: 'Boleta de venta',
        ),
        VisitSale(
          number: 51,
          deposit: true,
          voided: false,
          total: 50,
          paymentMethods: ['Yape'],
          soldByName: 'Rita Paz',
          documentName: 'Boleta de venta',
        ),
      ],
      'cita-12' => const [
        VisitSale(
          number: 44,
          deposit: false,
          voided: true,
          total: 150,
          paymentMethods: ['Efectivo'],
          soldByName: 'Rita Paz',
        ),
      ],
      _ => const [],
    };
  }

  /// Cuántas citas del historial se han pedido cada vez.
  final visitLimits = <int>[];

  @override
  Future<ClientVisits> visits(
    String clientId, {
    required int historyLimit,
  }) async {
    _failIfAsked();
    visitLimits.add(historyLimit);
    return clientId == camila.id
        ? ClientVisits(
            upcoming: camilaUpcoming,
            history: camilaHistory.take(historyLimit).toList(),
            historyTotal: camilaHistory.length,
            completed: 4,
            lastCompletedOn: DateTime(2025, 11, 3, 10),
          )
        : const ClientVisits();
  }

  /// Las faltas de Camila.
  ClientAttendance camilaAttendance = ClientAttendance(
    total: 1,
    depositRequired: false,
    incidents: [
      AttendanceIncident(
        id: 'falta-1',
        noShow: true,
        day: DateTime(2026, 10, 6),
      ),
    ],
  );

  /// Las faltas justificadas y lo que se ha apuntado de las autorizaciones, en orden.
  final justified = <({String incidentId, String reason})>[];
  final answers = <({AuthorizationKind kind, bool accepted})>[];

  /// Quién respondió con ella en cada respuesta apuntada; `null` si nadie.
  final guardians = <AuthorizationGuardian?>[];

  /// La clienta es menor de edad: lo que responde lo firma también su tutor.
  bool minor = false;

  /// Lo que respondió a la privacidad en la tablet; `null` si aún no se le ha pedido.
  bool? privacyAccepted = true;

  /// Lo que respondió Camila a las fotos en la tablet; `null` si aún no se le ha preguntado.
  bool? camilaPhotos = false;

  /// Lo último apuntado de palabra de una autorización; `null` si nada.
  bool? _lastSaid(AuthorizationKind kind) =>
      answers.where((answer) => answer.kind == kind).lastOrNull?.accepted;

  @override
  Future<void> justifyIncident(String incidentId, String reason) async {
    _failIfAsked();
    justified.add((incidentId: incidentId, reason: reason));
    camilaAttendance = ClientAttendance(
      total: camilaAttendance.total,
      depositRequired: false,
      incidents: [
        for (final incident in camilaAttendance.incidents)
          AttendanceIncident(
            id: incident.id,
            noShow: incident.noShow,
            day: incident.day,
            justification: incident.id == incidentId
                ? reason
                : incident.justification,
          ),
      ],
    );
  }

  @override
  Future<void> answerAuthorization(
    String clientId,
    AuthorizationKind kind, {
    required bool accepted,
    AuthorizationGuardian? guardian,
  }) async {
    _failIfAsked();
    answers.add((kind: kind, accepted: accepted));
    guardians.add(guardian);
  }

  void _failIfAsked() {
    final failure = this.failure;
    if (failure != null) {
      this.failure = null;
      throw failure;
    }
  }

  @override
  Future<ClientPage> search(String text, {required int page}) async {
    _failIfAsked();
    searches.add((text: text, page: page));
    final needle = text.toLowerCase();
    final found = clients
        .where(
          (client) =>
              client.fullName.toLowerCase().contains(needle) ||
              client.phone.contains(needle) ||
              (client.document ?? '').contains(needle),
        )
        .toList();
    return ClientPage(
      total: found.length,
      items: found.skip(page * pageSize).take(pageSize).toList(),
    );
  }

  @override
  Future<ClientProfile> profile(String clientId) async {
    _failIfAsked();
    final client = clients.where((client) => client.id == clientId).firstOrNull;
    if (client == null) {
      throw const ClientsFailure(ClientsFailureReason.gone);
    }
    final full = client.id == camila.id;
    return ClientProfile(
      id: client.id,
      fullName: client.fullName,
      phone: client.phone,
      email: full ? 'camila.paredes@correo.pe' : null,
      documentType: client.document == null ? null : 'DNI',
      documentNumber: client.document,
      birthDate: full ? DateTime(1994, 5, 14) : births[client.id],
      internalNotes: full ? 'Suele llegar diez minutos antes.' : null,
      tags: [
        for (final id in tagsOf[client.id] ?? const <String>{})
          centerTags.where((tag) => tag.id == id).firstOrNull ??
              ClientTag(id: id, name: _tagNames[id] ?? id),
      ],
      fullRegistration: client.fullRegistration,
      since: DateTime.utc(2025, 3, 12, 15),
    );
  }

  @override
  Future<ClientAttendance> attendance(String clientId) async {
    _failIfAsked();
    return clientId == camila.id
        ? camilaAttendance
        : const ClientAttendance(total: 0, depositRequired: false);
  }

  @override
  Future<List<ClientAuthorization>> authorizations(String clientId) async => [
    ClientAuthorization(
      kind: AuthorizationKind.privacy,
      accepted: privacyAccepted,
      decidedAt: privacyAccepted == null ? null : DateTime.utc(2025, 3, 12, 15),
    ),
    // Camila dijo que no a las fotos en la tablet.
    ClientAuthorization(
      kind: AuthorizationKind.photos,
      accepted:
          _lastSaid(AuthorizationKind.photos) ??
          (clientId == camila.id ? camilaPhotos : null),
      decidedAt: clientId == camila.id && camilaPhotos != null
          ? DateTime.utc(2025, 3, 12, 15)
          : null,
      guardianRequired: minor,
    ),
    ClientAuthorization(
      kind: AuthorizationKind.marketing,
      accepted: _lastSaid(AuthorizationKind.marketing),
      decidedAt: answers.isEmpty ? null : DateTime.utc(2026, 11, 18, 15),
      guardianRequired: minor,
    ),
    // El centro no tiene publicado el texto para publicar fotos: no se pregunta.
    const ClientAuthorization(
      kind: AuthorizationKind.publicity,
      accepted: null,
      published: false,
    ),
  ];

  @override
  Future<bool> hasAlerts(String clientId) async =>
      clientId == camila.id && (camilaAlerts?.isNotEmpty ?? false);

  /// Veces que se ha pedido una ficha clínica, que queda como acceso a ella.
  int clinicalReads = 0;

  /// Las fotos que se han pedido, en orden.
  final photosRead = <String>[];

  @override
  Future<ClinicalRecord> clinicalRecord(String clientId) async {
    _failIfAsked();
    clinicalReads++;
    if (clientId != camila.id) {
      return const ClinicalRecord(
        alerts: [],
        questionnaire: QuestionnaireState.missing,
        answers: [],
        allergyTests: [],
        notes: [],
        photos: [],
      );
    }
    return ClinicalRecord(
      alerts: camilaAlerts ?? const [],
      questionnaire: QuestionnaireState.valid,
      questionnaireValidUntil: DateTime(2027, 11, 12),
      answers: const [
        HealthAnswer(
          question: '¿Tomas algún medicamento?',
          answer: 'Isotretinoína',
          alert: true,
        ),
        HealthAnswer(
          question: '¿Estás embarazada?',
          answer: 'No',
          alert: false,
        ),
      ],
      allergyTests: [
        AllergyTest(
          testedOn: DateTime(2026, 11, 10),
          substance: 'Tinte de pestañas',
          result: 'Sin reacción',
        ),
        ...allergyTests,
      ],
      notes: [
        SessionNoteEntry(
          lineId: 'linea-19',
          serviceName: 'Depilación láser axilas',
          writtenAt: DateTime.utc(2026, 11, 19, 16),
          complete: true,
          values: const [
            (label: 'Fototipo', value: 'III'),
            (label: 'Zona', value: 'Axilas'),
          ],
          observations: 'Sin incidencias.',
        ),
        SessionNoteEntry(
          lineId: 'linea-12',
          writtenAt: DateTime.utc(2026, 11, 12, 16),
          complete: false,
          values: const [],
        ),
      ],
      // En la del 19 confirmó que nada había cambiado y respondió lo del láser; en la del
      // 12 rellenó el cuestionario entero.
      visitAnswers: const [
        VisitAnswers(
          appointmentId: 'cita-19',
          kind: VisitAnswersKind.noChange,
          answers: [],
        ),
        VisitAnswers(
          appointmentId: 'cita-19',
          lineId: 'linea-19',
          kind: VisitAnswersKind.treatment,
          answers: [
            HealthAnswer(
              question: '¿Ha tomado el sol esta semana?',
              answer: 'Sí',
              alert: true,
            ),
          ],
        ),
        VisitAnswers(
          appointmentId: 'cita-12',
          kind: VisitAnswersKind.full,
          answers: [
            HealthAnswer(
              question: '¿Tomas algún medicamento?',
              answer: 'Isotretinoína',
              alert: true,
            ),
          ],
        ),
      ],
      photos: [
        SessionPhoto(
          id: 'foto-despues',
          appointmentId: 'cita-19',
          lineId: 'linea-19',
          before: false,
          takenAt: DateTime.utc(2026, 11, 19, 16, 30),
        ),
        SessionPhoto(
          id: 'foto-antes',
          appointmentId: 'cita-19',
          lineId: 'linea-19',
          before: true,
          takenAt: DateTime.utc(2026, 11, 19, 15, 30),
        ),
        SessionPhoto(
          id: 'foto-vieja',
          appointmentId: 'cita-12',
          lineId: 'linea-12',
          before: true,
          takenAt: DateTime.utc(2026, 11, 12, 15, 30),
        ),
      ],
    );
  }

  /// Los documentos firmados que se han descargado, en orden.
  final documentsRead = <String>[];

  @override
  Future<List<SignedDocument>> signedDocuments(String clientId) async {
    _failIfAsked();
    if (clientId != camila.id) {
      return const [];
    }
    return [
      SignedDocument(
        id: 'doc-consentimiento',
        consent: true,
        signedAt: DateTime.utc(2026, 11, 19, 15),
        serviceName: 'Depilación láser axilas',
        guardianName: 'Rosa Paredes',
        appointmentId: 'cita-19',
        lineId: 'linea-19',
        // Su documento vale un año: hasta entonces no vuelve a firmarlo para ese servicio.
        validUntil: DateTime(2027, 11, 19),
      ),
      // Firmado, pero su servicio no llegó a iniciarse: sin cerrar.
      SignedDocument(
        id: 'doc-sin-cerrar',
        consent: true,
        signedAt: DateTime.utc(2026, 11, 15, 15),
        serviceName: 'Peeling químico',
        sealed: false,
        appointmentId: 'cita-sin-hacer',
        lineId: 'linea-sin-hacer',
      ),
      SignedDocument(
        id: 'doc-cuestionario',
        consent: false,
        signedAt: DateTime.utc(2026, 11, 12, 15),
        appointmentId: 'cita-12',
      ),
    ];
  }

  @override
  Future<Uint8List> document(String documentId) async {
    documentsRead.add(documentId);
    return tinyImage;
  }

  @override
  Future<Uint8List> photo(String photoId) async {
    photosRead.add(photoId);
    return tinyImage;
  }
}

/// Una imagen PNG de un píxel: lo mínimo que la pantalla puede pintar.
final Uint8List tinyImage = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA'
  '60e6kgAAAABJRU5ErkJggg==',
);
