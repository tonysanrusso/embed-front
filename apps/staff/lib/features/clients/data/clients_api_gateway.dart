import 'dart:typed_data';

import 'package:embed_api/embed_api.dart' as dto;

import '../../../core/api/api_client.dart';
import '../../../core/api/tag_color.dart';

import 'package:embed_shared/api/api_failure.dart';

import '../../../core/api/branch_directory.dart';
import '../domain/model/client_attendance.dart';
import '../domain/model/client_visits.dart';
import '../domain/model/client_authorization.dart';
import '../domain/model/client_credit.dart';
import '../domain/model/client_document_type.dart';
import '../domain/model/client_draft.dart';
import '../domain/model/client_list_item.dart';
import '../domain/model/client_page.dart';
import '../domain/model/client_profile.dart';
import '../domain/model/client_tag.dart';
import '../domain/model/clinical_record.dart';
import '../domain/model/clients_failure.dart';
import '../domain/port/clients_gateway.dart';

/// Las clientas contra la API de la app.
///
/// Todo momento que entrega (un alta, una firma, una foto) va ya en la hora de la sede,
/// que es la que se lee en pantalla.
class ClientsApiGateway implements ClientsGateway {
  const ClientsApiGateway(this._client, this._branches);

  /// Cuántas clientas trae cada tramo de una búsqueda.
  static const pageSize = 30;

  // Códigos de error del back (tabla de app-api.yaml) que las clientas distinguen; el
  // resto llega como un fallo sin motivo propio.
  static const _reasons = {
    'ERR-CLI-404': ClientsFailureReason.gone,
    'ERR-CLI-4223': ClientsFailureReason.gone,
    'ERR-CLI-4221': ClientsFailureReason.documentInvalid,
    'ERR-CLI-409': ClientsFailureReason.tagNameTaken,
    'ERR-CLI-4225': ClientsFailureReason.authorizationTextMissing,
    'ERR-CLI-4226': ClientsFailureReason.guardianRequired,
    'ERR-APT-4042': ClientsFailureReason.gone,
    'ERR-CLI-4229': ClientsFailureReason.openAppointments,
    'ERR-CLI-42210': ClientsFailureReason.onWaitlist,
    'ERR-CLI-42211': ClientsFailureReason.hasCredit,
    'ERR-CTR-4031': ClientsFailureReason.centerSuspended,
    'ERR-SAL-4228': ClientsFailureReason.creditInvalid,
    'ERR-SAL-4221': ClientsFailureReason.cashClosed,
    'ERR-SAL-4044': ClientsFailureReason.gone,
  };

  final ApiClient _client;
  final BranchDirectory _branches;

  @override
  Future<ClientPage> search(String text, {required int page}) =>
      _guarded(() async {
        final found = await _client.send(
          (api) => api.getAppClientsApi().searchClients(
            search: text.isEmpty ? null : text,
            page: page,
            size: pageSize,
          ),
        );
        final branch = await _branches.main();
        return ClientPage(
          total: found.page.totalElements,
          items: [for (final client in found.content) _item(client, branch)],
        );
      });

  @override
  Future<ClientProfile> profile(String clientId) => _guarded(() async {
    final client = await _client.send(
      (api) => api.getAppClientsApi().getClient(id: clientId),
    );
    final name = client.fullName;
    final phone = client.phone;
    // Una ficha fusionada o suprimida ya no tiene datos que enseñar.
    if (client.status != dto.ClientStatus.ACTIVE ||
        name == null ||
        phone == null) {
      throw const ClientsFailure(ClientsFailureReason.gone);
    }
    final birthDate = client.birthDate;
    final branch = await _branches.main();
    return ClientProfile(
      id: client.id,
      fullName: name,
      phone: phone,
      email: client.email,
      documentType: client.identityDocumentType,
      documentNumber: client.identityDocumentNumber,
      birthDate: birthDate == null ? null : DateTime.parse(birthDate),
      internalNotes: client.internalNotes,
      tags: [for (final tag in client.tags) _tag(tag)],
      fullRegistration:
          client.registrationLevel == dto.ClientRegistrationLevel.FULL,
      since: branch.wallClock(client.createdAt),
    );
  });

  @override
  Future<List<ClientDocumentType>> documentTypes() => _guarded(() async {
    final types = await _client.send(
      (api) => api.getAppClientsApi().listClientDocumentTypes(),
    );
    return [
      for (final type in types)
        ClientDocumentType(
          code: type.code,
          name: type.name,
          digitsOnly: type.digitsOnly,
        ),
    ];
  });

  @override
  Future<List<ClientTag>> tags() => _guarded(() async {
    final tags = await _client.send(
      (api) => api.getAppClientsApi().listClientTags(),
    );
    return tags.map(_tag).toList();
  });

  @override
  Future<ClientTag> createTag({required String name, int? color}) =>
      _guarded(() async {
        final created = await _client.send(
          (api) => api.getAppClientsApi().createClientTag(
            clientTagRequest: dto.ClientTagRequest(
              name: name,
              color: _hex(color),
            ),
          ),
        );
        return _tag(created);
      });

  @override
  Future<void> updateTag(ClientTag tag) => _guarded(
    () => _client.send(
      (api) => api.getAppClientsApi().updateClientTag(
        id: tag.id,
        clientTagRequest: dto.ClientTagRequest(
          name: tag.name,
          color: _hex(tag.color),
          active: tag.active,
        ),
      ),
    ),
  );

  static ClientTag _tag(dto.ClientTagResponse tag) => ClientTag(
    id: tag.id,
    name: tag.name,
    color: tagColorOf(tag.color),
    active: tag.active,
  );

  static String? _hex(int? color) => color == null
      ? null
      : '#${(color & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

  @override
  Future<ClientCredit> credit(String clientId) => _guarded(() async {
    final credit = await _client.send(
      (api) => api.getAppSalesApi().getClientCredit(id: clientId),
    );
    return _credit(credit);
  });

  @override
  Future<List<RefundMethod>> refundMethods() => _guarded(() async {
    final methods = await _client.send(
      (api) => api.getAppCenterApi().listPaymentMethods(),
    );
    return [
      for (final method in [
        ...methods,
      ]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder)))
        if (method.enabled) RefundMethod(id: method.id, name: method.name),
    ];
  });

  @override
  Future<void> refundCredit(
    String clientId, {
    required double amount,
    required String methodId,
  }) => _guarded(
    () => _client.send(
      (api) => api.getAppSalesApi().refundClientCredit(
        id: clientId,
        creditRefundRequest: dto.CreditRefundRequest(
          amount: amount,
          paymentMethodId: methodId,
        ),
      ),
    ),
  );

  /// Los movimientos llegan del más antiguo al más reciente; se enseñan al revés.
  Future<ClientCredit> _credit(dto.ClientCreditResponse credit) async {
    final branch = await _branches.main();
    return ClientCredit(
      balance: credit.balance.toDouble(),
      movements: [
        for (final movement in credit.movements.reversed)
          CreditMovement(
            origin: switch (movement.origin) {
              dto.CreditOrigin.DEPOSIT => CreditOrigin.deposit,
              dto.CreditOrigin.UNPERFORMED_SERVICE =>
                CreditOrigin.unperformedService,
              dto.CreditOrigin.SALE_VOID => CreditOrigin.saleVoid,
              dto.CreditOrigin.SALE_USE => CreditOrigin.saleUse,
              dto.CreditOrigin.CASH_REFUND => CreditOrigin.cashRefund,
              dto.CreditOrigin.EXPIRY => CreditOrigin.expiry,
            },
            amount: movement.amount.toDouble(),
            at: branch.wallClock(movement.occurredAt),
          ),
      ],
    );
  }

  @override
  Future<List<ClientListItem>> duplicates(String phone) => _guarded(() async {
    final found = await _client.send(
      (api) => api.getAppClientsApi().findClientDuplicates(phone: phone),
    );
    // Para avisar de una ficha repetida no se cuentan sus visitas.
    return [for (final client in found) _item(client, null)];
  });

  @override
  Future<String> register(ClientDraft draft) => _guarded(() async {
    final created = await _client.send(
      (api) =>
          api.getAppClientsApi().registerClient(clientRequest: _request(draft)),
    );
    return created.id;
  });

  @override
  Future<void> update(String clientId, ClientDraft draft) => _guarded(() async {
    // Guardar sustituye la ficha entera: lo que este formulario no toca (sus datos
    // fiscales) se vuelve a enviar tal como está ahora.
    final current = await _client.send(
      (api) => api.getAppClientsApi().getClient(id: clientId),
    );
    await _client.send(
      (api) => api.getAppClientsApi().updateClient(
        id: clientId,
        clientRequest: _request(draft, fiscalData: current.fiscalData),
      ),
    );
  });

  @override
  Future<void> requestExport(String clientId) => _guarded(
    () => _client.send(
      (api) => api.getAppExportsApi().requestClientExport(id: clientId),
    ),
  );

  @override
  Future<void> merge({required String keepId, required String duplicateId}) =>
      _guarded(
        () => _client.send(
          (api) => api.getAppClientMaintenanceApi().mergeClient(
            id: keepId,
            clientMergeRequest: dto.ClientMergeRequest(
              duplicateClientId: duplicateId,
            ),
          ),
        ),
      );

  @override
  Future<void> suppress(String clientId) => _guarded(
    () => _client.send(
      (api) => api.getAppClientsApi().anonymizeClient(id: clientId),
    ),
  );

  static dto.ClientRequest _request(
    ClientDraft draft, {
    List<dto.ClientFiscalData>? fiscalData,
  }) {
    final birthDate = draft.birthDate;
    return dto.ClientRequest(
      fullName: draft.fullName,
      phone: draft.phone,
      email: draft.email,
      identityDocumentType: draft.documentType,
      identityDocumentNumber: draft.documentNumber,
      birthDate: birthDate == null ? null : Branch.dateText(birthDate),
      internalNotes: draft.internalNotes,
      tagIds: draft.tagIds,
      fiscalData: fiscalData,
    );
  }

  /// [branch] pasa sus visitas a la hora de la sede; sin ella no se cuentan.
  static ClientListItem _item(
    dto.ClientSummaryResponse client,
    Branch? branch,
  ) => ClientListItem(
    id: client.id,
    fullName: client.fullName,
    phone: client.phone,
    document: client.identityDocumentNumber,
    fullRegistration:
        client.registrationLevel == dto.ClientRegistrationLevel.FULL,
    tags: [
      for (final tag in client.tags)
        (name: tag.name, color: tagColorOf(tag.color)),
    ],
    lastVisit: switch ((branch, client.lastVisitAt)) {
      (final branch?, final at?) => branch.wallClock(at),
      _ => null,
    },
    nextAppointment: switch ((branch, client.nextAppointmentAt)) {
      (final branch?, final at?) => branch.wallClock(at),
      _ => null,
    },
  );

  static VisitState _visitState(
    dto.ClientVisitStatus status,
    dto.AppointmentCancellationCause? cause,
  ) => switch (status) {
    dto.ClientVisitStatus.PENDING_DEPOSIT => VisitState.awaitingDeposit,
    dto.ClientVisitStatus.BOOKED ||
    dto.ClientVisitStatus.CONFIRMED => VisitState.reserved,
    dto.ClientVisitStatus.ARRIVED ||
    dto.ClientVisitStatus.IN_PROGRESS => VisitState.inCenter,
    dto.ClientVisitStatus.COMPLETED => VisitState.attended,
    dto.ClientVisitStatus.NOT_PERFORMED => VisitState.notPerformed,
    dto.ClientVisitStatus.CANCELLED_ON_TIME ||
    dto.ClientVisitStatus.CANCELLED_LATE =>
      cause == dto.AppointmentCancellationCause.CENTER
          ? VisitState.cancelledByCenter
          : VisitState.cancelled,
    dto.ClientVisitStatus.NO_SHOW => VisitState.noShow,
  };

  @override
  Future<ClientVisits> visits(
    String clientId, {
    required int historyLimit,
  }) => _guarded(() async {
    final visits = await _client.send(
      (api) => api.getAppClientsApi().listClientVisits(
        id: clientId,
        historyLimit: historyLimit,
      ),
    );
    final branch = await _branches.main();
    return ClientVisits(
      upcoming: [
        for (final next in visits.upcoming) _visit(next, branch, ahead: true),
      ],
      history: [
        for (final past in visits.history) _visit(past, branch, ahead: false),
      ],
      historyTotal: visits.historyTotal,
      completed: visits.completed,
      lastCompletedOn: switch (visits.lastCompletedAt) {
        null => null,
        final last => branch.wallClock(last),
      },
    );
  });

  @override
  Future<ClientVisit> visit(String clientId, String appointmentId) =>
      _guarded(() async {
        final visit = await _client.send(
          (api) => api.getAppClientsApi().getClientVisit(
            id: clientId,
            appointmentId: appointmentId,
          ),
        );
        final state = _visitState(visit.status, visit.cancellationCause);
        return _visit(
          visit,
          await _branches.main(),
          // Por delante está lo que sigue en pie y no ha acabado.
          ahead:
              (state == VisitState.awaitingDeposit ||
                  state == VisitState.reserved ||
                  state == VisitState.inCenter) &&
              visit.endsAt.isAfter(DateTime.now()),
        );
      });

  static ClientVisit _visit(
    dto.ClientVisitResponse visit,
    Branch branch, {
    required bool ahead,
  }) => ClientVisit(
    appointmentId: visit.appointmentId,
    startsAt: branch.wallClock(visit.startsAt),
    state: _visitState(visit.status, visit.cancellationCause),
    total: visit.totalAmount.toDouble(),
    ahead: ahead,
    cancellationReason: visit.cancellationReason,
    closedByName: visit.closedByName,
    closedAt: switch (visit.closedAt) {
      null => null,
      final closedAt => branch.wallClock(closedAt),
    },
    services: [
      for (final service in visit.services)
        VisitService(
          lineId: service.lineId,
          name: service.name,
          professionalName: service.professionalName,
          performed: service.performed,
          notPerformedReason: service.notPerformedReason,
          coveringConsent: switch (service.consentCover) {
            null => null,
            final cover => (
              documentId: cover.documentId,
              signedOn: branch.wallClock(cover.signedAt),
            ),
          },
        ),
    ],
  );

  @override
  Future<List<VisitSale>> visitSales(String appointmentId) =>
      _guarded(() async {
        final sales = await _client.send(
          (api) => api.getAppCashApi().listAppointmentSales(id: appointmentId),
        );
        return [
          for (final sale in sales)
            VisitSale(
              number: sale.number,
              deposit: sale.kind == dto.SaleKind.DEPOSIT,
              voided: sale.voided,
              total: sale.total.toDouble(),
              paymentMethods: sale.paymentMethods,
              soldByName: sale.soldByName,
              documentName: sale.documentName,
            ),
        ];
      });

  @override
  Future<ClientAttendance> attendance(String clientId) => _guarded(() async {
    final attendance = await _client.send(
      (api) => api.getAppAgendaApi().getClientAttendance(id: clientId),
    );
    final branch = await _branches.main();
    return ClientAttendance(
      total: attendance.total,
      depositRequired: attendance.depositRequired,
      incidents: [
        for (final incident in attendance.incidents)
          AttendanceIncident(
            id: incident.id,
            noShow: incident.type == dto.AttendanceIncidentType.NO_SHOW,
            day: branch.wallClock(incident.occurredAt),
            justification: incident.justified
                ? incident.justificationReason ?? ''
                : null,
          ),
      ],
    );
  });

  @override
  Future<void> justifyIncident(String incidentId, String reason) => _guarded(
    () => _client.send(
      (api) => api.getAppAgendaApi().justifyAttendanceIncident(
        id: incidentId,
        incidentJustificationRequest: dto.IncidentJustificationRequest(
          reason: reason,
        ),
      ),
    ),
  );

  @override
  Future<void> answerAuthorization(
    String clientId,
    AuthorizationKind kind, {
    required bool accepted,
    AuthorizationGuardian? guardian,
  }) => _guarded(
    () => _client.send(
      (api) => api.getAppClientsApi().recordClientAuthorization(
        id: clientId,
        clientAuthorizationRequest: dto.ClientAuthorizationRequest(
          type: switch (kind) {
            AuthorizationKind.privacy => dto.AuthorizationType.PRIVACY_POLICY,
            AuthorizationKind.photos => dto.AuthorizationType.CLINICAL_PHOTOS,
            AuthorizationKind.marketing => dto.AuthorizationType.MARKETING,
            AuthorizationKind.publicity =>
              dto.AuthorizationType.PHOTO_PUBLICITY,
          },
          decision: accepted
              ? dto.AuthorizationDecision.ACCEPTED
              : dto.AuthorizationDecision.REJECTED,
          guardianName: guardian?.name,
          guardianDocument: guardian?.document,
        ),
      ),
    ),
  );

  @override
  Future<List<ClientAuthorization>> authorizations(String clientId) => _guarded(
    () async {
      final found = await _client.send(
        (api) => api.getAppClientsApi().listClientAuthorizations(id: clientId),
      );
      final branch = await _branches.main();
      return [
        for (final authorization in found)
          ClientAuthorization(
            kind: switch (authorization.type) {
              dto.AuthorizationType.PRIVACY_POLICY => AuthorizationKind.privacy,
              dto.AuthorizationType.CLINICAL_PHOTOS => AuthorizationKind.photos,
              dto.AuthorizationType.MARKETING => AuthorizationKind.marketing,
              dto.AuthorizationType.PHOTO_PUBLICITY =>
                AuthorizationKind.publicity,
            },
            accepted: switch (authorization.decision) {
              null => null,
              dto.AuthorizationDecision.ACCEPTED => true,
              dto.AuthorizationDecision.REJECTED => false,
            },
            decidedAt: switch (authorization.decidedAt) {
              null => null,
              final decidedAt => branch.wallClock(decidedAt),
            },
            published: authorization.currentVersionNumber != null,
            guardianRequired: authorization.guardianRequired,
          ),
      ];
    },
  );

  @override
  Future<bool> hasAlerts(String clientId) => _guarded(() async {
    final summary = await _client.send(
      (api) => api.getAppClinicalApi().getClinicalSummary(id: clientId),
    );
    return summary.hasAlerts;
  });

  @override
  Future<List<SignedDocument>> signedDocuments(String clientId) =>
      _guarded(() async {
        final documents = await _client.send(
          (api) => api.getAppClinicalApi().listSignedDocuments(id: clientId),
        );
        final branch = await _branches.main();
        final now = branch.now();
        final today = DateTime(now.year, now.month, now.day);
        DateTime? day(String? date) =>
            date == null ? null : DateTime.parse(date);
        return [
          for (final document in documents)
            SignedDocument(
              id: document.id,
              consent: document.type == dto.SignedDocumentType.CONSENT,
              signedAt: branch.wallClock(document.signedAt),
              serviceName: document.serviceName,
              guardianName: document.guardianName,
              sealed: document.sealed_,
              appointmentId: document.appointmentId,
              lineId: document.lineId,
              validUntil: day(document.validUntil),
              expired: day(document.validUntil)?.isBefore(today) ?? false,
            ),
        ];
      });

  @override
  Future<ClinicalRecord> clinicalRecord(String clientId) => _guarded(() async {
    final record = await _client.send(
      (api) => api.getAppClinicalApi().getClinicalRecord(id: clientId),
    );
    final validUntil = record.questionnaire.validUntil;
    final branch = await _branches.main();
    DateTime? local(DateTime? instant) =>
        instant == null ? null : branch.wallClock(instant);
    return ClinicalRecord(
      alerts: [
        for (final alert in record.alerts)
          if (alert.active)
            ClinicalAlert(
              id: alert.id,
              kind: switch (alert.type) {
                dto.ClientAlertType.ALLERGY => AlertKind.allergy,
                dto.ClientAlertType.CONTRAINDICATION =>
                  AlertKind.contraindication,
                dto.ClientAlertType.QUESTIONNAIRE => AlertKind.questionnaire,
              },
              description: alert.description,
            ),
      ],
      questionnaire: switch (record.questionnaire.state) {
        dto.QuestionnaireState.MISSING => QuestionnaireState.missing,
        dto.QuestionnaireState.VALID => QuestionnaireState.valid,
        dto.QuestionnaireState.EXPIRED => QuestionnaireState.expired,
      },
      questionnaireValidUntil: validUntil == null
          ? null
          : DateTime.parse(validUntil),
      answers: [
        for (final answer in record.questionnaire.answers)
          HealthAnswer(
            question: answer.question,
            answer: answer.answer,
            alert: answer.alert,
          ),
      ],
      visitAnswers: [
        for (final answered in record.visitAnswers)
          VisitAnswers(
            appointmentId: answered.appointmentId,
            lineId: answered.lineId,
            kind: switch (answered.kind) {
              dto.QuestionnaireAnswersKind.FULL => VisitAnswersKind.full,
              dto.QuestionnaireAnswersKind.NO_CHANGE =>
                VisitAnswersKind.noChange,
              dto.QuestionnaireAnswersKind.TREATMENT =>
                VisitAnswersKind.treatment,
            },
            answers: [
              for (final answer in answered.answers)
                HealthAnswer(
                  question: answer.question,
                  answer: answer.answer,
                  alert: answer.alert,
                ),
            ],
          ),
      ],
      allergyTests: [
        for (final test in record.allergyTests)
          AllergyTest(
            testedOn: DateTime.parse(test.testedOn),
            substance: test.substance,
            result: test.result,
          ),
      ],
      notes: [
        for (final note in record.notes)
          SessionNoteEntry(
            lineId: note.lineId,
            serviceName: note.serviceName,
            writtenAt: local(note.completedAt ?? note.updatedAt),
            complete: note.complete,
            values: [
              for (final value in note.values)
                if (value.value case final written? when written.isNotEmpty)
                  (label: value.label, value: written),
            ],
            observations: note.freeText,
          ),
      ]..sort((a, b) => _latestFirst(a.writtenAt, b.writtenAt)),
      photos: [
        for (final photo in record.photos)
          SessionPhoto(
            id: photo.id,
            appointmentId: photo.appointmentId,
            lineId: photo.lineId,
            before: photo.moment == dto.PhotoMoment.BEFORE,
            takenAt: branch.wallClock(photo.takenAt),
          ),
      ],
    );
  });

  @override
  Future<void> addAlert(
    String clientId, {
    required AlertKind kind,
    required String description,
  }) => _guarded(
    () => _client.send(
      (api) => api.getAppClinicalApi().addClientAlert(
        id: clientId,
        clientAlertRequest: dto.ClientAlertRequest(
          type: switch (kind) {
            AlertKind.allergy => dto.ClientAlertType.ALLERGY,
            AlertKind.contraindication => dto.ClientAlertType.CONTRAINDICATION,
            AlertKind.questionnaire => dto.ClientAlertType.QUESTIONNAIRE,
          },
          description: description,
        ),
      ),
    ),
  );

  @override
  Future<void> removeAlert(String alertId) => _guarded(
    () => _client.send(
      (api) => api.getAppClinicalApi().deactivateClientAlert(id: alertId),
    ),
  );

  @override
  Future<void> addAllergyTest(String clientId, AllergyTest test) => _guarded(
    () => _client.send(
      (api) => api.getAppClinicalApi().addAllergyTest(
        id: clientId,
        allergyTestRequest: dto.AllergyTestRequest(
          testedOn: Branch.dateText(test.testedOn),
          substance: test.substance,
          result: test.result,
        ),
      ),
    ),
  );

  @override
  Future<Uint8List> document(String documentId) => _guarded(
    () => _client.send(
      (api) => api.getAppClinicalApi().getDocumentFile(id: documentId),
    ),
  );

  @override
  Future<Uint8List> photo(String photoId) => _guarded(
    () => _client.send(
      (api) => api.getAppClinicalApi().getPhotoFile(id: photoId),
    ),
  );

  /// De la más reciente a la más antigua; las que no tienen fecha, al final.
  static int _latestFirst(DateTime? a, DateTime? b) {
    if (a == null || b == null) {
      return a == null ? (b == null ? 0 : 1) : -1;
    }
    return b.compareTo(a);
  }

  Future<T> _guarded<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on ApiUnreachable {
      throw const ClientsFailure(ClientsFailureReason.unreachable);
    } on ApiRejection catch (rejection) {
      throw ClientsFailure(
        _reasons[rejection.code] ?? ClientsFailureReason.unexpected,
      );
    } on ApiFailure {
      throw const ClientsFailure(ClientsFailureReason.unexpected);
    }
  }
}
