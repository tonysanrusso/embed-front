import 'dart:convert';
import 'dart:io';

import 'package:embed_staff/core/api/api_client.dart';
import 'package:embed_staff/core/api/branch_directory.dart';
import 'package:embed_staff/features/access/data/access_api_gateway.dart';
import 'package:embed_staff/features/agenda/data/agenda_api_gateway.dart';
import 'package:embed_staff/features/agenda/data/session_api_gateway.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_appointment.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_failure.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_viewer.dart';
import 'package:embed_staff/features/agenda/domain/model/appointment_status.dart';
import 'package:embed_staff/features/agenda/domain/model/my_day.dart';
import 'package:embed_staff/features/agenda/domain/model/photo_moment.dart';
import 'package:embed_staff/features/agenda/domain/model/visit_action.dart';
import 'package:embed_staff/features/agenda/domain/model/visit_step.dart';
import 'package:embed_staff/features/booking/data/booking_api_gateway.dart';
import 'package:embed_staff/features/booking/domain/model/booking_professional.dart';
import 'package:embed_staff/features/clients/data/clients_api_gateway.dart';
import 'package:embed_staff/features/clients/domain/model/client_draft.dart';
import 'package:embed_staff/features/client_mode/data/client_mode_api_gateway.dart';
import 'package:embed_staff/features/client_mode/domain/model/client_mode_failure.dart';
import 'package:embed_staff/features/client_mode/domain/model/client_question.dart';
import 'package:embed_staff/features/client_mode/domain/model/client_step.dart';
import 'package:embed_staff/features/client_mode/domain/model/guardian.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/live_booking.dart';

/// Los pasos de la cita, el modo clienta y el inicio con PIN contra el back real del entorno
/// local.
///
/// No forma parte de `flutter test`: necesita el back en el 8081 y los datos de ejemplo de
/// embed-back cargados, con su láser con consentimiento. Se lanza a propósito:
///
///     flutter test integration/client_mode_live_test.dart
///
/// Reserva un láser de verdad, marca la llegada, hace lo que haría la clienta en la tablet
/// y lo inicia su profesional con su PIN. Al acabar marca el servicio como no realizado: la
/// cita queda cerrada, sin importe y sin ocupar agenda, y en la ficha de la clienta quedan
/// sus respuestas y el consentimiento firmado.
void main() {
  final sample = jsonDecode(
    File('../../../embed-back/dev/sample-data/output/sample-center.json')
        .readAsStringSync(),
  ) as Map<String, dynamic>;
  final baseUrl = sample['api'] as String;
  final deviceToken =
      (sample['device'] as Map<String, dynamic>)['token'] as String;
  final pins = sample['pins'] as Map<String, dynamic>;

  // Un PNG de un píxel: lo mínimo que el servidor acepta como imagen de una firma.
  final signature = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
  );

  // Las conexiones abiertas. Se cierran al final del todo: la limpieza de la cita de la
  // prueba todavía las usa.
  final clients = <ApiClient>[];
  tearDownAll(() {
    for (final client in clients) {
      client.close();
    }
  });

  /// Abre sesión con el PIN de esa persona y devuelve su conexión.
  Future<ApiClient> login(String name) async {
    final client = ApiClient(baseUrl: baseUrl);
    clients.add(client);
    final access = AccessApiGateway(client);
    final employee = (await access.pinRoster(deviceToken: deviceToken))
        .employees
        .firstWhere((employee) => employee.fullName == name);
    await access.loginWithPin(
      deviceToken: deviceToken,
      employeeId: employee.id,
      pin: pins[name] as String,
    );
    return client;
  }

  /// Respuestas que valen para las preguntas obligatorias: «no» o la primera opción.
  Map<String, String> answersTo(List<ClientQuestion> questions) => {
    for (final question in questions.where((question) => question.mandatory))
      question.id: switch (question.kind) {
        QuestionKind.yesNo => ClientQuestion.no,
        QuestionKind.choice => question.options.first,
        QuestionKind.text => 'Nada que señalar',
      },
  };

  const laser = 'Depilación láser axilas';

  /// Reserva el láser de axilas para esa clienta a tres días vista o más, con [note] para
  /// reconocer la cita, y devuelve el día y quién lo hace.
  Future<({DateTime day, BookingProfessional lucia})> bookLaser(
    BookingApiGateway booking,
    AgendaApiGateway reception,
    String clientId,
    String note,
  ) async {
    final booked = await bookService(
      booking,
      reception,
      serviceName: laser,
      clientId: clientId,
      note: note,
    );
    expect(booked.professional.fullName, 'Lucía Fernández');
    return (day: booked.day, lucia: booked.professional);
  }

  /// Una visita entera de la clienta cuyo nombre contiene [clientSearch]: reserva, llegada,
  /// lo que le toca en la tablet e inicio con PIN. Si es menor de edad, [guardian] es quien
  /// la acompaña y firma con ella. Con [onPaper], el consentimiento no se firma en la tablet:
  /// se registra con la foto del documento en papel.
  Future<void> wholeVisit(
    String clientSearch, {
    Guardian? guardian,
    bool onPaper = false,
  }) async {
    // La cita de la prueba se reconoce en la agenda por su nota. Lleva la hora de esta
    // ejecución: las de otras, ya cerradas, siguen en el día con la suya.
    final note = 'Prueba automática del modo clienta · ${DateTime.now()}';
    // Recepción reserva el láser y marca la llegada.
    final rosa = await login('Rosa Mendoza');
    final rosaBranches = BranchDirectory(rosa);
    final booking = BookingApiGateway(rosa, rosaBranches);
    final reception = AgendaApiGateway(rosa, rosaBranches);
    final who = (await booking.searchClients(clientSearch)).first;
    final (:day, :lucia) = await bookLaser(booking, reception, who.id, note);
    Future<AgendaAppointment?> booked(AgendaApiGateway agenda) async =>
        (await agenda.loadDay(day)).appointments
            .where((a) => a.notes == note)
            .firstOrNull;
    // Pase lo que pase, la cita de la prueba no se queda ocupando el hueco: se cancela
    // si la clienta aún no ha llegado y, si ya llegó, su servicio se da por no realizado.
    var session = reception;
    addTearDown(() async {
      final left = await booked(session);
      if (left == null) {
        return;
      }
      if (left.canCancel) {
        await session.act(left.id, VisitAction.cancel);
        return;
      }
      final pending = left.services.where((s) => !s.resolved).firstOrNull;
      if (pending != null) {
        await session.dropService(left.id, pending.lineId, 'Fin de la prueba');
      }
    });
    final appointment = (await booked(reception))!;
    // El láser ocupa una cabina, y la cita dice cuál sin ir a buscarla.
    expect(appointment.services.single.roomName, isNotEmpty);
    final line = appointment.services.single;
    expect(line.requiresConsent, isTrue);

    await reception.act(appointment.id, VisitAction.arrive);

    // Al llegar aparecen sus pasos: el consentimiento siempre, y sin firmar.
    final flow = await reception.flow(appointment.id);
    expect(flow.awaitsClient, isTrue);
    expect(flow.consentSigned, isNot(contains(line.lineId)));
    final consent = flow.steps.singleWhere(
      (step) => step.kind == VisitStepKind.consent,
    );
    expect(consent.lineId, line.lineId);
    expect(consent.pending, isTrue);
    expect(consent.skippable, isFalse);
    expect(
      (await reception.skipReasons(VisitStepKind.photoAuthorization))
          .map((reason) => reason.description),
      contains('La clienta no quiso fotos'),
    );
    // El consentimiento no se omite, lo pida quien lo pida.
    await expectLater(
      reception.skipStep(appointment.id, consent.id, reasonText: 'Prueba'),
      throwsA(isA<AgendaFailure>()),
    );

    // Lucía, que es quien lo hace, entra en la tablet. Desde aquí todo va con su sesión.
    final professional = await login('Lucía Fernández');
    final agenda = AgendaApiGateway(
      professional,
      BranchDirectory(professional),
    );
    session = agenda;

    // Sin firmar no empieza, ni con el PIN bueno.
    await expectLater(
      agenda.startService(
        appointment.id,
        line.lineId,
        alertsAcknowledged: true,
        pin: pins['Lucía Fernández'] as String,
      ),
      throwsA(
        isA<AgendaFailure>().having(
          (failure) => failure.reason,
          'reason',
          AgendaFailureReason.outdated,
        ),
      ),
    );

    // La tablet pasa a la clienta: hace lo que le falte, que depende de sus visitas
    // anteriores. Lo último es siempre la firma, con el consentimiento de hoy.
    final clientMode = ClientModeApiGateway(professional);
    final notes = SessionApiGateway(professional);
    final visit = await clientMode.load(
      appointmentId: appointment.id,
      clientId: who.id,
    );
    expect(visit.clientName, who.fullName);
    // Que sea menor de edad lo dice el servidor: entonces lo primero es quien la acompaña,
    // que no se guarda por sí solo: va con todo lo que viene después.
    expect(visit.minor, guardian != null);
    expect(visit.steps().first is GuardianStep, guardian != null);
    expect(visit.steps().last, isA<SignStep>());

    // Sus datos y sus fotos: dos respuestas que se guardan por separado.
    final permissions = visit.permissions;
    if (permissions != null && permissions.asksPrivacy) {
      expect(permissions.privacyText, contains('Estética Lumière'));
      await clientMode.answerPrivacy(
        appointment.id,
        accepted: true,
        guardian: guardian,
      );
    }
    if (permissions != null && permissions.asksPhotos) {
      expect(permissions.photosText, isNotNull);
      await clientMode.answerPhotos(
        appointment.id,
        accepted: true,
        guardian: guardian,
      );
    }

    // El cuestionario: quien ya lo rellenó en otra visita ve lo que dijo y confirma, sin
    // firmar; quien no, lo rellena entero y lo firma con la firma del final.
    final questionnaire = visit.questionnaire;
    if (questionnaire != null) {
      expect(questionnaire.questions, isNotEmpty);
      expect(questionnaire.treatments.single.lineId, line.lineId);
      final treatments = {
        for (final treatment in questionnaire.treatments)
          treatment.lineId: answersTo(treatment.questions),
      };
      if (questionnaire.confirmable) {
        expect(questionnaire.previousAnswers, isNotEmpty);
        await clientMode.confirmQuestionnaire(
          appointment.id,
          treatments: treatments,
        );
      } else {
        await clientMode.submitQuestionnaire(
          appointment.id,
          answers: answersTo(questionnaire.questions),
          treatments: treatments,
          signature: signature,
          guardian: guardian,
          guardianSignature: guardian == null ? null : signature,
        );
      }
    }

    // El consentimiento de hoy, con esa misma firma. El documento llega ya relleno con
    // sus datos y quien la atiende.
    final document = visit.consents.single;
    expect(document.lineId, line.lineId);
    expect(document.serviceName, laser);
    expect(document.text, contains(who.fullName));
    expect(document.text, contains('Lucía Fernández'));
    expect(document.text, isNot(contains('{{')));
    if (onPaper) {
      // En papel: de una menor el servidor pide antes quién firma con ella, y la app lo
      // distingue para preguntarlo sin repetir la foto.
      if (guardian != null) {
        await expectLater(
          notes.registerPaperConsent(
            appointment.id,
            document.lineId,
            photo: signature,
          ),
          throwsA(
            isA<AgendaFailure>().having(
              (failure) => failure.reason,
              'reason',
              AgendaFailureReason.guardianRequired,
            ),
          ),
        );
      }
      await notes.registerPaperConsent(
        appointment.id,
        document.lineId,
        photo: signature,
        guardianName: guardian?.name,
        guardianDocument: guardian?.document,
      );
      // Ya tiene su consentimiento: firmarlo otra vez en la tablet no vale, y la app lo
      // da por resuelto.
      await expectLater(
        clientMode.signConsent(
          appointment.id,
          document.lineId,
          signature: signature,
          guardian: guardian,
          guardianSignature: guardian == null ? null : signature,
        ),
        throwsA(
          isA<ClientModeFailure>().having(
            (failure) => failure.reason,
            'reason',
            ClientModeFailureReason.alreadyResolved,
          ),
        ),
      );
    } else {
      if (guardian != null) {
        // El servidor no admite la firma de una menor sin la de quien la acompaña.
        await expectLater(
          clientMode.signConsent(
            appointment.id,
            document.lineId,
            signature: signature,
          ),
          throwsA(isA<ClientModeFailure>()),
        );
      }
      await clientMode.signConsent(
        appointment.id,
        document.lineId,
        signature: signature,
        guardian: guardian,
        guardianSignature: guardian == null ? null : signature,
      );
    }

    // De vuelta en el detalle: nada pendiente de la clienta, y el consentimiento firmado.
    final after = await agenda.flow(appointment.id);
    expect(after.awaitsClient, isFalse);
    expect(after.consentSigned, contains(line.lineId));
    expect(
      (await clientMode.load(
        appointmentId: appointment.id,
        clientId: who.id,
      )).steps(),
      isEmpty,
    );

    // Las fotos de antes: con la primera, su paso queda hecho.
    expect(after.photosPending(line.lineId, PhotoMoment.before), isTrue);
    await notes.addPhoto(
      appointment.id,
      line.lineId,
      moment: PhotoMoment.before,
      photo: signature,
    );
    expect(
      (await agenda.flow(appointment.id))
          .photosPending(line.lineId, PhotoMoment.before),
      isFalse,
    );
    // Lucía lo inicia con su PIN. Uno que no es el suyo no vale.
    final alerts = await agenda.clientAlerts(who.id, withContent: true);
    await expectLater(
      agenda.startService(
        appointment.id,
        line.lineId,
        alertsAcknowledged: alerts != null,
        pin: '0000',
      ),
      throwsA(
        isA<AgendaFailure>().having(
          (failure) => failure.reason,
          'reason',
          AgendaFailureReason.wrongPin,
        ),
      ),
    );
    await agenda.startService(
      appointment.id,
      line.lineId,
      alertsAcknowledged: alerts != null,
      pin: pins['Lucía Fernández'] as String,
    );
    final started = (await booked(agenda))!;
    expect(started.visit, VisitStatus.inProgress);
    expect(started.services.single.status, LineStatus.inProgress);

    // «Mi día» de Lucía ese día: su servicio es el que tiene en marcha, y recepción, que no
    // lo realiza, no lo tiene en el suyo.
    final lucias = MyDay.of(
      day: await agenda.loadDay(day),
      flows: await agenda.myFlows(day),
      viewer: AgendaViewer(
        employeeId: lucia.id,
        frontDesk: false,
        clinicalPermission: true,
      ),
    );
    final mine = lucias.services.where(
      (service) => service.appointment.id == appointment.id,
    );
    expect(mine.single.moment, MyServiceMoment.inProgress);
    expect(lucias.now?.moment, MyServiceMoment.inProgress);
    expect((await reception.myFlows(day)).containsKey(appointment.id), isFalse);

    // Con el servicio en curso, Lucía escribe las notas de la sesión: a medias primero, y
    // siguen pendientes; terminadas después, y el paso de la cita queda hecho.
    final blank = await notes.note(appointment.id, line.lineId);
    expect(
      blank.fields.map((field) => field.label),
      containsAll(['Fototipo', 'Zona', 'Potencia, en J/cm²']),
    );
    expect(blank.complete, isFalse);
    expect(
      (await agenda.flow(appointment.id)).notesPending(line.lineId),
      isTrue,
    );

    await notes.saveNote(
      appointment.id,
      line.lineId,
      values: blank.toSave({'Fototipo': 'III'}),
      observations: '',
      complete: false,
    );
    final draft = await notes.note(appointment.id, line.lineId);
    expect(draft.values, {'Fototipo': 'III'});
    expect(draft.complete, isFalse);
    expect(
      (await agenda.flow(appointment.id)).notesPending(line.lineId),
      isTrue,
    );

    final written = {
      'Fototipo': 'III',
      'Zona': 'Axilas',
      'Potencia, en J/cm²': '14,5',
    };
    expect(draft.completableWith(written, 'Buena tolerancia.'), isTrue);
    await notes.saveNote(
      appointment.id,
      line.lineId,
      values: draft.toSave(written),
      observations: 'Buena tolerancia.',
      complete: true,
    );
    final finished = await notes.note(appointment.id, line.lineId);
    expect(finished.complete, isTrue);
    // El número llega al servidor con punto decimal, se escribiera como se escribiera.
    expect(finished.values['Potencia, en J/cm²'], '14.5');
    expect(finished.observations, 'Buena tolerancia.');
    expect(
      (await agenda.flow(appointment.id)).notesPending(line.lineId),
      isFalse,
    );
    // Y las de después, que cierran lo que la sesión deja en su ficha.
    await notes.addPhoto(
      appointment.id,
      line.lineId,
      moment: PhotoMoment.after,
      photo: signature,
    );
    expect(
      (await agenda.flow(appointment.id))
          .photosPending(line.lineId, PhotoMoment.after),
      isFalse,
    );
    // Fin de la prueba: no se realiza, y la cita deja la agenda sin importe.
    await agenda.dropService(appointment.id, line.lineId, 'Fin de la prueba');
    final closed = await booked(agenda);
    expect(
      closed?.services.single.status,
      anyOf(isNull, LineStatus.notPerformed),
    );
  }

  test(
    'la clienta firma en la tablet y su profesional inicia el láser con su PIN',
    () => wholeVisit('Daniela'),
  );

  test(
    'con una menor de edad firma también quien la acompaña',
    () => wholeVisit(
      'Valentina',
      guardian: const Guardian(
        name: 'Rosa Pinto Salas',
        document: 'DNI 40112233',
      ),
    ),
  );
  test(
    'el consentimiento de una menor se registra en papel, con quien firma con ella',
    () => wholeVisit(
      'Valentina',
      guardian: const Guardian(
        name: 'Rosa Pinto Salas',
        document: 'DNI 40112233',
      ),
      onPaper: true,
    ),
  );

  test('a una clienta con registro básico recepción le completa los datos desde la cita', () async {
    final rosa = await login('Rosa Mendoza');
    final rosaBranches = BranchDirectory(rosa);
    final booking = BookingApiGateway(rosa, rosaBranches);
    final reception = AgendaApiGateway(rosa, rosaBranches);
    final records = ClientsApiGateway(rosa, rosaBranches);

    // La clienta de las pruebas, con solo nombre y teléfono.
    const phone = '+51900000099';
    ClientDraft draft({String? number, DateTime? birthDate}) => ClientDraft(
      fullName: 'Prueba Automática de Clientas',
      phone: phone,
      documentType: 'DNI',
      documentNumber: number,
      birthDate: birthDate,
      internalNotes: 'La usan las pruebas de la app. No es una clienta real.',
    );
    final known = await records.duplicates(phone);
    final clientId = known.isEmpty
        ? await records.register(draft())
        : known.first.id;
    await records.update(clientId, draft());
    addTearDown(() => records.update(clientId, draft()));

    final note = 'Prueba automática de completar datos · ${DateTime.now()}';
    final (:day, lucia: _) = await bookLaser(
      booking,
      reception,
      clientId,
      note,
    );
    Future<AgendaAppointment?> booked() async =>
        (await reception.loadDay(day)).appointments
            .where((a) => a.notes == note)
            .firstOrNull;
    addTearDown(() async {
      final left = await booked();
      final pending = left?.services.where((s) => !s.resolved).firstOrNull;
      if (left != null && left.canCancel) {
        await reception.act(left.id, VisitAction.cancel);
      } else if (left != null && pending != null) {
        await reception.dropService(
          left.id,
          pending.lineId,
          'Fin de la prueba',
        );
      }
    });
    final appointment = (await booked())!;

    // Al llegar, la cita pide sus datos: el láser exige registro completo.
    await reception.act(appointment.id, VisitAction.arrive);
    expect((await reception.flow(appointment.id)).registrationPending, isTrue);

    // Con la ficha aún incompleta, el paso no se puede dar por hecho.
    await expectLater(
      reception.completeRegistration(appointment.id),
      throwsA(
        isA<AgendaFailure>().having(
          (failure) => failure.reason,
          'motivo',
          AgendaFailureReason.outdated,
        ),
      ),
    );

    // Recepción completa el documento y la fecha de nacimiento, y el paso queda hecho.
    await records.update(
      clientId,
      draft(number: '40990099', birthDate: DateTime(1991, 2, 28)),
    );
    await reception.completeRegistration(appointment.id);
    final after = await reception.flow(appointment.id);
    expect(after.registrationPending, isFalse);
    expect(
      after.steps
          .singleWhere((step) => step.kind == VisitStepKind.registrationData)
          .status,
      VisitStepStatus.done,
    );
  });
}
