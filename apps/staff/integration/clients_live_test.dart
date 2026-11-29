import 'dart:convert';
import 'dart:io';

import 'package:embed_staff/core/api/api_client.dart';
import 'package:embed_staff/core/api/branch_directory.dart';
import 'package:embed_staff/features/access/data/access_api_gateway.dart';
import 'package:embed_staff/features/clients/data/clients_api_gateway.dart';
import 'package:embed_staff/features/clients/domain/model/client_authorization.dart';
import 'package:embed_staff/features/clients/domain/model/client_draft.dart';
import 'package:embed_staff/features/clients/domain/model/client_tag.dart';
import 'package:embed_staff/features/clients/domain/model/clients_failure.dart';
import 'package:embed_staff/features/clients/domain/model/clinical_record.dart';
import 'package:embed_staff/features/booking/data/booking_api_gateway.dart';
import 'package:embed_staff/features/booking/domain/model/booking_line.dart';
import 'package:embed_staff/features/settings/data/data_exports_api_gateway.dart';
import 'package:flutter_test/flutter_test.dart';

/// Las clientas contra el back real del entorno local.
///
/// No forma parte de `flutter test`: necesita el back en el 8081 y los datos de ejemplo de
/// embed-back cargados. Se lanza a propósito:
///
///     flutter test integration/clients_live_test.dart
void main() {
  final sample = jsonDecode(
    File('../../../embed-back/dev/sample-data/output/sample-center.json')
        .readAsStringSync(),
  ) as Map<String, dynamic>;
  final deviceToken =
      (sample['device'] as Map<String, dynamic>)['token'] as String;
  final pins = sample['pins'] as Map<String, dynamic>;

  /// Abre sesión con el PIN de esa persona y devuelve las clientas con su sesión.
  Future<ClientsApiGateway> enter(String who) async {
    final client = ApiClient(baseUrl: sample['api'] as String);
    addTearDown(client.close);
    final access = AccessApiGateway(client);
    final employees = (await access.pinRoster(deviceToken: deviceToken))
        .employees;
    await access.loginWithPin(
      deviceToken: deviceToken,
      employeeId: employees.firstWhere((e) => e.fullName == who).id,
      pin: pins[who] as String,
    );
    return ClientsApiGateway(client, BranchDirectory(client));
  }

  test(
    'la ficha trae sus citas, con el nombre de lo que se hace y de quién',
    () async {
      final clients = await enter('Rosa Mendoza');
      // Daniela es la clienta con la que las pruebas reservan y atienden: tiene historial.
      final daniela = (await clients.search('Daniela', page: 0)).items.single;

      final visits = await clients.visits(daniela.id, historyLimit: 3);

      expect(visits.historyTotal, greaterThan(0));
      expect(visits.history.length, lessThanOrEqualTo(3));
      expect(visits.hasMore, visits.historyTotal > visits.history.length);
      for (final visit in [...visits.upcoming, ...visits.history]) {
        expect(visit.services, isNotEmpty);
        expect(visit.services.first.name, isNotEmpty);
        expect(visit.services.first.professionalName, isNotEmpty);
      }
      // De la más reciente a la más antigua, y lo de por delante al revés.
      final past = [for (final visit in visits.history) visit.startsAt];
      expect(past, [...past]..sort((a, b) => b.compareTo(a)));
      final next = [for (final visit in visits.upcoming) visit.startsAt];
      expect(next, [...next]..sort());
      if (visits.completed > 0) {
        expect(visits.lastCompletedOn, isNotNull);
      }

      // Con todo el historial pedido ya no queda más.
      final all = await clients.visits(daniela.id, historyLimit: 100);
      expect(all.history.length, all.historyTotal.clamp(0, 100));
    },
  );

  test(
    'recepción busca clientas y lee su ficha, sin el contenido clínico',
    () async {
      final clients = await enter('Rosa Mendoza');

      // Sin texto salen todas, por nombre.
      final all = await clients.search('', page: 0);
      expect(all.total, greaterThanOrEqualTo(11));
      final names = all.items.map((client) => client.fullName).toList();
      expect(
        names,
        containsAll(['Daniela Huamán Castro', 'Valentina Rojas Pinto']),
      );
      expect(names.first.compareTo(names.last), lessThan(0));

      // Por un trozo del nombre; la ficha completa y la básica se distinguen.
      final valentina = (await clients.search(
        'valentina',
        page: 0,
      )).items.single;
      expect(valentina.fullRegistration, isTrue);
      expect(valentina.document, isNotNull);
      final karina = (await clients.search('Karina', page: 0)).items.single;
      expect(karina.fullRegistration, isFalse);
      expect(karina.document, isNull);
      expect((await clients.search('no-existe-nadie-así', page: 0)).total, 0);

      final profile = await clients.profile(valentina.id);
      expect(profile.fullName, 'Valentina Rojas Pinto');
      expect(profile.birthDate, DateTime(2010, 6, 15));
      expect(profile.document, endsWith(valentina.document!));
      expect(profile.document, isNot(valentina.document));
      expect(profile.fullRegistration, isTrue);
      expect((await clients.profile(karina.id)).birthDate, isNull);

      // Sus faltas y lo que ha autorizado: las pruebas del modo clienta le hicieron aceptar
      // la privacidad.
      final attendance = await clients.attendance(valentina.id);
      expect(attendance.total, greaterThanOrEqualTo(0));
      final authorizations = await clients.authorizations(valentina.id);
      expect(
        authorizations.map((authorization) => authorization.kind),
        containsAll([AuthorizationKind.privacy, AuthorizationKind.photos]),
      );
      final privacy = authorizations.firstWhere(
        (authorization) => authorization.kind == AuthorizationKind.privacy,
      );
      expect(privacy.accepted, isTrue);
      expect(privacy.decidedAt, isNotNull);

      // Recepción no tiene permiso clínico: de las alertas sabe si las hay, y su ficha
      // clínica no la puede leer.
      expect(await clients.hasAlerts(valentina.id), isA<bool>());
      await expectLater(
        clients.clinicalRecord(valentina.id),
        throwsA(isA<ClientsFailure>()),
      );

      // Una ficha que no existe se distingue de un fallo cualquiera.
      await expectLater(
        clients.profile('00000000-0000-7000-8000-000000000000'),
        throwsA(
          isA<ClientsFailure>().having(
            (failure) => failure.reason,
            'motivo',
            ClientsFailureReason.gone,
          ),
        ),
      );
    },
  );

  test(
    'quien tiene permiso clínico lee su ficha clínica y ve sus fotos',
    () async {
      final clients = await enter('Lucía Fernández');
      final daniela = (await clients.search('Daniela', page: 0)).items.single;

      final record = await clients.clinicalRecord(daniela.id);

      // Las alertas son las mismas de las que se avisa sin decir qué dicen.
      expect(record.alerts.isNotEmpty, await clients.hasAlerts(daniela.id));
      expect(
        record.alerts.every((alert) => alert.description.isNotEmpty),
        isTrue,
      );
      // Daniela es la clienta de las pruebas del modo clienta: ha rellenado su
      // cuestionario, ha firmado consentimientos y tiene notas y fotos de sus sesiones.
      expect(record.questionnaire, QuestionnaireState.valid);
      expect(record.questionnaireValidUntil, isNotNull);
      expect(record.answers, isNotEmpty);
      // Lo firmado va aparte de la ficha: cada consentimiento, con su servicio.
      final documents = await clients.signedDocuments(daniela.id);
      expect(documents.any((document) => document.consent), isTrue);
      expect(documents.any((document) => !document.consent), isTrue);
      expect(
        documents
            .where((document) => document.consent)
            .every((document) => document.serviceName != null),
        isTrue,
      );
      expect(
        documents.first.signedAt.isBefore(documents.last.signedAt),
        isFalse,
      );
      expect(
        record.notes.any(
          (note) => note.values.any((value) => value.label == 'Zona'),
        ),
        isTrue,
      );

      // Un documento firmado en la tablet se descarga como PDF; uno firmado en papel es
      // la foto del documento.
      final onTablet = documents.firstWhere((document) => !document.onPaper);
      final pdf = await clients.document(onTablet.id);
      expect(String.fromCharCodes(pdf.take(4)), '%PDF');

      // El saldo es cosa de quien lleva la caja: a una profesional no se le da.
      await expectLater(
        clients.credit(daniela.id),
        throwsA(isA<ClientsFailure>()),
      );

      // Las fotos salen por visita, con las de antes y las de después, y se descargan.
      final visits = record.photoVisits;
      expect(visits, isNotEmpty);
      expect(
        visits.expand((visit) => [...visit.before, ...visit.after]).length,
        record.photos.length,
      );
      expect(visits.any((visit) => visit.before.isNotEmpty), isTrue);
      expect(visits.any((visit) => visit.after.isNotEmpty), isTrue);
      final bytes = await clients.photo(record.photos.first.id);
      expect(bytes.length, greaterThan(50));
    },
  );

  test('recepción da de alta una clienta y rectifica sus datos', () async {
    final clients = await enter('Rosa Mendoza');

    // Los tipos de documento son los del país del centro, con el DNI por delante.
    final types = await clients.documentTypes();
    expect(types.first.code, 'DNI');
    expect(types.map((type) => type.code), contains('CE'));
    expect(types.every((type) => type.name.isNotEmpty), isTrue);

    // La clienta de la prueba es siempre la misma: se da de alta la primera vez y después
    // se reconoce por su teléfono, que es lo que avisa de un posible duplicado.
    const phone = '+51900000099';
    ClientDraft draft({String? number, DateTime? birthDate}) => ClientDraft(
      fullName: '  Prueba Automática de Clientas ',
      phone: '+51 900 000 099',
      documentType: 'DNI',
      documentNumber: number,
      birthDate: birthDate,
      internalNotes: 'La usan las pruebas de la app. No es una clienta real.',
    );
    final known = await clients.duplicates(phone);
    final id = known.isEmpty ? await clients.register(draft()) : known.first.id;
    expect((await clients.duplicates(phone)).map((client) => client.id), [id]);

    // Con nombre y teléfono, el registro es básico.
    await clients.update(id, draft());
    final basic = await clients.profile(id);
    expect(basic.fullName, 'Prueba Automática de Clientas');
    expect(basic.phone, phone);
    expect(basic.fullRegistration, isFalse);
    expect(basic.document, isNull);

    // Un número que no tiene el formato de su documento se rechaza, y se distingue.
    await expectLater(
      clients.update(id, draft(number: '12')),
      throwsA(
        isA<ClientsFailure>().having(
          (failure) => failure.reason,
          'motivo',
          ClientsFailureReason.documentInvalid,
        ),
      ),
    );

    // Con documento y fecha de nacimiento, el registro queda completo.
    await clients.update(
      id,
      draft(number: '40990099', birthDate: DateTime(1991, 2, 28)),
    );
    final full = await clients.profile(id);
    expect(full.fullRegistration, isTrue);
    expect(full.document, 'DNI 40990099');
    expect(full.birthDate, DateTime(1991, 2, 28));
    expect(full.internalNotes, contains('pruebas de la app'));
    expect((await clients.search('40990099', page: 0)).items.single.id, id);

    // Las etiquetas del centro se le pueden poner y quitar; rectificar sin tocarlas no las
    // inventa. El saldo a favor lo consulta recepción.
    final tags = await clients.tags();
    if (tags.isNotEmpty) {
      await clients.update(
        id,
        ClientDraft(
          fullName: 'Prueba Automática de Clientas',
          phone: phone,
          tagIds: {tags.first.id},
        ),
      );
      expect((await clients.profile(id)).tags.single.name, tags.first.name);
    }
    // No tiene saldo a favor. Sus movimientos, si los tuvo, van del más reciente al más
    // antiguo; y devolverle dinero no es cosa de recepción.
    final credit = await clients.credit(id);
    expect(credit.balance, 0);
    for (final (index, movement) in credit.movements.indexed.skip(1)) {
      expect(movement.at.isAfter(credit.movements[index - 1].at), isFalse);
    }
    final methods = await clients.refundMethods();
    expect(methods, isNotEmpty);
    await expectLater(
      clients.refundCredit(id, amount: 1, methodId: methods.first.id),
      throwsA(isA<ClientsFailure>()),
    );

    // Se deja como al principio, para la siguiente vez.
    await clients.update(id, draft());
    expect((await clients.profile(id)).tags, isEmpty);
  });

  test(
    'con permiso clínico se anotan y se retiran alertas y pruebas de alergia',
    () async {
      final clients = await enter('Lucía Fernández');
      final id = (await clients.duplicates('+51900000099')).single.id;
      // Lo que una ejecución anterior dejara a medias, fuera.
      for (final alert in (await clients.clinicalRecord(id)).alerts) {
        if (alert.manual) {
          await clients.removeAlert(alert.id);
        }
      }
      expect(await clients.hasAlerts(id), isFalse);

      await clients.addAlert(
        id,
        kind: AlertKind.contraindication,
        description: 'Prueba: no usar láser en la zona tatuada',
      );
      final alert = (await clients.clinicalRecord(id)).alerts.single;
      expect(alert.kind, AlertKind.contraindication);
      expect(alert.description, 'Prueba: no usar láser en la zona tatuada');
      expect(alert.manual, isTrue);
      expect(await clients.hasAlerts(id), isTrue);

      // Retirada, deja de avisar.
      await clients.removeAlert(alert.id);
      expect((await clients.clinicalRecord(id)).alerts, isEmpty);
      expect(await clients.hasAlerts(id), isFalse);

      // Las pruebas de alergia no se borran: se anota una sola vez y se reconoce después.
      const substance = 'Prueba automática: tinte';
      if ((await clients.clinicalRecord(id)).allergyTests
          .every((test) => test.substance != substance)) {
        await clients.addAllergyTest(
          id,
          AllergyTest(
            testedOn: DateTime(2026, 11, 18),
            substance: substance,
            result: 'Sin reacción a las 48 horas',
          ),
        );
      }
      final test = (await clients.clinicalRecord(id)).allergyTests
          .singleWhere((test) => test.substance == substance);
      expect(test.testedOn, DateTime(2026, 11, 18));
      expect(test.result, 'Sin reacción a las 48 horas');
    },
  );

  test('una administradora fusiona dos fichas, pide su archivo y suprime sus datos', () async {
    final api = ApiClient(baseUrl: sample['api'] as String);
    addTearDown(api.close);
    final access = AccessApiGateway(api);
    final employees = (await access.pinRoster(deviceToken: deviceToken))
        .employees;
    await access.loginWithPin(
      deviceToken: deviceToken,
      employeeId: employees
          .firstWhere((e) => e.fullName == 'Valeria Quispe')
          .id,
      pin: pins['Valeria Quispe'] as String,
    );
    final branches = BranchDirectory(api);
    final clients = ClientsApiGateway(api, branches);
    final booking = BookingApiGateway(api, branches);
    Matcher fails(ClientsFailureReason reason) => throwsA(
      isA<ClientsFailure>().having((f) => f.reason, 'reason', reason),
    );

    // Dos fichas de la misma persona, con teléfonos propios de la prueba. Si una pasada
    // anterior no terminó, se siguen usando las que dejó.
    const kept = (name: 'Prueba de Fusión Uno', phone: '+51900000097');
    const twin = (name: 'Prueba de Fusión Dos', phone: '+51900000098');
    Future<String> ensure(({String name, String phone}) who) async {
      final known = await clients.duplicates(who.phone);
      return known.isEmpty
          ? await clients.register(
              ClientDraft(
                fullName: who.name,
                phone: who.phone,
                internalNotes: 'La usan las pruebas de la app.',
              ),
            )
          : known.first.id;
    }

    final keepId = await ensure(kept);
    final twinId = await ensure(twin);

    // Nada de esto es de recepción.
    final reception = await enter('Rosa Mendoza');
    await expectLater(reception.requestExport(keepId), throwsA(anything));
    await expectLater(
      reception.merge(keepId: keepId, duplicateId: twinId),
      throwsA(anything),
    );
    await expectLater(reception.suppress(twinId), throwsA(anything));

    // Fusionadas, queda la primera con sus datos; la otra deja de usarse y de salir.
    await clients.merge(keepId: keepId, duplicateId: twinId);
    final merged = await clients.profile(keepId);
    expect(merged.fullName, kept.name);
    expect(merged.phone, kept.phone);
    await expectLater(
      clients.profile(twinId),
      fails(ClientsFailureReason.gone),
    );
    expect(await clients.duplicates(twin.phone), isEmpty);
    await expectLater(
      clients.merge(keepId: keepId, duplicateId: twinId),
      fails(ClientsFailureReason.gone),
    );

    // Su archivo se pide y sale en la lista de copias del centro.
    await clients.requestExport(keepId);
    final exports = await DataExportsApiGateway(api).exports();
    expect(
      exports.all.where((export) => export.clientName == kept.name),
      isNotEmpty,
    );

    // Mientras siga en la lista de espera, sus datos no se suprimen.
    final catalog = await booking.loadCatalog();
    BookingLine? line;
    for (final service in catalog.services.where((s) => !s.hasVariants)) {
      final choices = await booking.serviceChoices(service.id);
      final enabled = catalog.professionals.where(
        (professional) => choices.professionalIds.contains(professional.id),
      );
      if (enabled.isNotEmpty) {
        line = BookingLine(service: service, professional: enabled.first);
        break;
      }
    }
    final now = DateTime.now().toUtc();
    final day = DateTime.utc(now.year, now.month, now.day + 10);
    await booking.addToWaitlist(
      clientId: keepId,
      line: line!,
      from: day,
      to: day,
      notes: 'Prueba automática del frontal',
    );
    await expectLater(
      clients.suppress(keepId),
      fails(ClientsFailureReason.onWaitlist),
    );
    for (final entry in (await booking.waitlist()).where(
      (entry) => entry.client.id == keepId,
    )) {
      await booking.stopWaiting(entry.id);
    }

    // Sin nada pendiente, se suprimen: ya no hay ficha que enseñar ni que encontrar.
    await clients.suppress(keepId);
    await expectLater(
      clients.profile(keepId),
      fails(ClientsFailureReason.gone),
    );
    expect(await clients.duplicates(kept.phone), isEmpty);
  });

  test('recepción crea una etiqueta, la cambia y deja de ofrecerla', () async {
    final clients = await enter('Rosa Mendoza');
    const name = 'Prueba del frontal';
    const green = 0xFF25584D;

    // Las del centro llegan con su color.
    final before = await clients.tags();
    expect(before.firstWhere((tag) => tag.name == 'VIP').color, 0xFFC9A227);

    // La etiqueta de la prueba es siempre la misma: se crea la primera vez y después se
    // reutiliza, que la pasada anterior la dejó sin ofrecer.
    final known = before.where((tag) => tag.name == name).firstOrNull;
    final id =
        known?.id ?? (await clients.createTag(name: name, color: green)).id;
    await clients.updateTag(ClientTag(id: id, name: name, color: green));
    Future<ClientTag> current() async =>
        (await clients.tags()).firstWhere((tag) => tag.id == id);
    var tag = await current();
    expect((tag.name, tag.color, tag.active), (name, green, true));

    // Otra con su nombre no se crea, cambie o no las mayúsculas.
    await expectLater(
      clients.createTag(name: name.toUpperCase()),
      throwsA(
        isA<ClientsFailure>().having(
          (failure) => failure.reason,
          'reason',
          ClientsFailureReason.tagNameTaken,
        ),
      ),
    );

    // Sin color y sin ofrecer: así no se le propone a nadie del centro.
    await clients.updateTag(ClientTag(id: id, name: name, active: false));
    tag = await current();
    expect((tag.color, tag.active), (null, false));
  });

  test('una falta se justifica y una autorización se apunta de palabra', () async {
    final reception = await enter('Rosa Mendoza');
    final admin = await enter('Valeria Quispe');
    final clientId = (await reception.duplicates('+51900000099')).single.id;

    // Las faltas llegan con su día y con si están justificadas.
    final attendance = await reception.attendance(clientId);
    expect(attendance.incidents.length, lessThanOrEqualTo(attendance.total));

    // Justificar es cosa de administración; y una falta que no existe se dice.
    await expectLater(
      reception.justifyIncident('00000000-0000-7000-8000-000000000000', 'x'),
      throwsA(isA<ClientsFailure>()),
    );
    await expectLater(
      admin.justifyIncident('00000000-0000-7000-8000-000000000000', 'x'),
      throwsA(
        isA<ClientsFailure>().having(
          (failure) => failure.reason,
          'reason',
          ClientsFailureReason.gone,
        ),
      ),
    );

    // Lo que se puede apuntar de palabra. Si el centro tiene publicado su texto, dice que
    // no y después que sí, y queda lo último; si no lo tiene, no hay nada que apuntar.
    for (final kind in [
      AuthorizationKind.marketing,
      AuthorizationKind.publicity,
    ]) {
      Future<ClientAuthorization> now() async =>
          (await reception.authorizations(clientId))
              .singleWhere((one) => one.kind == kind);
      if ((await now()).published) {
        await reception.answerAuthorization(clientId, kind, accepted: false);
        expect((await now()).accepted, isFalse);
        await reception.answerAuthorization(clientId, kind, accepted: true);
        expect((await now()).accepted, isTrue);
      } else {
        await expectLater(
          reception.answerAuthorization(clientId, kind, accepted: false),
          throwsA(
            isA<ClientsFailure>().having(
              (failure) => failure.reason,
              'reason',
              ClientsFailureReason.authorizationTextMissing,
            ),
          ),
        );
      }
    }
  });
}
