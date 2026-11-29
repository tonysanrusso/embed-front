import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:embed_backoffice/features/platform/data/app_versions_api_gateway.dart';
import 'package:embed_backoffice/features/platform/domain/model/app_version.dart';
import 'package:embed_backoffice/features/platform/domain/model/platform_failure.dart';
import 'package:embed_backoffice/core/api/panel_client.dart';
import 'package:embed_backoffice/features/access/data/session_api_gateway.dart';
import 'package:embed_backoffice/features/access/domain/model/access_failure.dart';
import 'package:embed_backoffice/features/centers/data/center_api_gateway.dart';
import 'package:embed_backoffice/features/centers/data/centers_api_gateway.dart';
import 'package:embed_backoffice/features/centers/domain/model/center_data.dart';
import 'package:embed_backoffice/features/centers/domain/model/center_row.dart';
import 'package:embed_backoffice/features/centers/domain/model/center_status.dart';
import 'package:embed_backoffice/features/centers/domain/model/centers_failure.dart';
import 'package:embed_backoffice/features/centers/domain/model/new_center.dart';
import 'package:embed_backoffice/features/offering/application/center_types_controller.dart';
import 'package:embed_backoffice/features/offering/application/client_terms_controller.dart';
import 'package:embed_backoffice/features/offering/application/offering_ports.dart';
import 'package:embed_backoffice/features/offering/data/base_catalogs_api_gateway.dart';
import 'package:embed_backoffice/features/offering/data/base_texts_api_gateway.dart';
import 'package:embed_backoffice/features/offering/data/center_types_api_gateway.dart';
import 'package:embed_backoffice/features/offering/data/client_terms_api_gateway.dart';
import 'package:embed_backoffice/features/offering/domain/model/base_catalog.dart';
import 'package:embed_backoffice/features/offering/domain/model/center_type.dart';
import 'package:embed_backoffice/features/offering/domain/model/client_term.dart';
import 'package:embed_backoffice/features/offering/domain/model/offering_failure.dart';
import 'package:embed_shared/api/no_retry.dart';
import 'package:embed_shared/templates/template_content.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// El panel contra el back y el Keycloak reales del entorno local.
///
/// No forma parte de `flutter test`: necesita el back en el 8081, Keycloak en el 8080 y
/// los datos de ejemplo de embed-back cargados. Se lanza a propósito:
///
///     flutter test integration --concurrency=1
///
/// Las cuentas salen del fichero que deja el cargador de datos de ejemplo; aquí no hay
/// ninguna credencial. No da de alta ningún centro: un centro no se puede borrar, y
/// quedaría en el entorno. Del alta se prueban los rechazos, que no crean nada.
///
/// Lo que se le cambia al centro de ejemplo (datos, estado, un módulo) se deja como
/// estaba. No se reenvía ninguna invitación ni se le cambia el correo a nadie: del acceso
/// se prueban la lista y los rechazos.
///
/// De lo que se ofrece a los centros no se da de alta nada (no se puede borrar): se guarda
/// lo que hay tal como está, se prueba el rechazo por nombre repetido, y el último de cada
/// lista sube un puesto y vuelve a bajar. Eso deja los órdenes seguidos (1, 2, 3…) si
/// tenían huecos, sin cambiar en qué orden salen. Del catálogo base se guarda uno de los
/// que hay tal como está —guardar lo sustituye entero, y queda igual— y se prueban los
/// rechazos. De los textos base no se publica ninguna versión ni se da de alta ninguno
/// (una versión publicada avisa a los centros y no se puede retirar): se guarda el nombre
/// de uno tal como está y se prueban los rechazos, que no publican nada.
void main() {
  const apiUrl = 'http://localhost:8081';
  const tokenUrl =
      'http://localhost:8080/realms/embed/protocol/openid-connect/token';
  final sample = jsonDecode(
    File('../../../embed-back/dev/sample-data/output/sample-center.json')
        .readAsStringSync(),
  ) as Map<String, dynamic>;
  final superadmin = sample['superadmin'] as Map<String, dynamic>;
  final owner = sample['owner'] as Map<String, dynamic>;
  final sampleCenter = sample['center'] as Map<String, dynamic>;
  final http = Dio();

  /// Token de identidad de una cuenta, con el cliente de Keycloak que solo existe en local.
  Future<String> identityToken(Map<String, dynamic> account) async {
    final response = await http.post<Map<String, dynamic>>(
      tokenUrl,
      data: {
        'grant_type': 'password',
        'client_id': 'embed-dev',
        'username': account['email'],
        'password': account['password'],
      },
      options: Options(contentType: Headers.formUrlEncodedContentType),
    );
    return response.data!['access_token'] as String;
  }

  Matcher failsWith(CentersFailureReason reason) =>
      throwsA(isA<CentersFailure>().having((f) => f.reason, 'reason', reason));

  late PanelClient client;
  late SessionApiGateway session;
  late CentersApiGateway centers;
  late CenterApiGateway center;
  final sampleId = sampleCenter['id'] as String;

  setUp(() {
    client = PanelClient(baseUrl: apiUrl);
    session = SessionApiGateway(client);
    centers = CentersApiGateway(client);
    center = CenterApiGateway(client);
  });

  tearDown(() => client.close());

  tearDownAll(http.close);

  /// Todos los centros de la plataforma, tramo a tramo.
  Future<List<CenterRow>> allCenters() async {
    final all = <CenterRow>[];
    for (var page = 0; ; page++) {
      final found = await centers.search(status: null, text: '', page: page);
      all.addAll(found.rows);
      if (!found.hasMore) {
        return all;
      }
    }
  }

  test('entra quien es del equipo de la plataforma, y nadie más', () async {
    final user = await session.open(await identityToken(superadmin));
    expect(user.superadmin, isTrue);
    expect(user.fullName, isNotEmpty);

    // La dueña de un centro se identifica bien en Keycloak, pero no es del equipo.
    session.close();
    await expectLater(
      session.open(await identityToken(owner)),
      throwsA(
        isA<AccessFailure>().having(
          (f) => f.reason,
          'reason',
          AccessFailureReason.notPanelUser,
        ),
      ),
    );
  });

  test('los centros se listan, se filtran y se buscan', () async {
    await session.open(await identityToken(superadmin));

    final all = await allCenters();
    final sampleRow = all.singleWhere((row) => row.id == sampleCenter['id']);
    expect(sampleRow.tradeName, sampleCenter['tradeName']);
    expect(sampleRow.ownerEmail, owner['email']);

    // Por nombre y por el correo de quien lo lleva.
    for (final text in ['lumi', owner['email'] as String]) {
      final found = await centers.search(status: null, text: text, page: 0);
      expect(found.rows.map((row) => row.id), contains(sampleCenter['id']));
    }
    final none = await centers.search(
      status: null,
      text: 'no-hay-ningún-centro-que-se-llame-así',
      page: 0,
    );
    expect(none.rows, isEmpty);
    expect(none.hasMore, isFalse);

    // Por estado: cada centro sale en el suyo, y solo en ese.
    for (final status in CenterStatus.values) {
      final found = await centers.search(status: status, text: '', page: 0);
      expect(found.rows.every((row) => row.status == status), isTrue);
      expect(
        found.rows.any((row) => row.id == sampleRow.id),
        status == sampleRow.status,
      );
    }
  });

  test('los países en los que opera la plataforma', () async {
    await session.open(await identityToken(superadmin));

    final countries = await centers.countries();
    final peru = countries.singleWhere((country) => country.code == 'PE');
    expect(peru.name, 'Perú');
    expect(peru.currency, 'PEN');
  });

  test('un alta que el servidor rechaza no crea ningún centro', () async {
    await session.open(await identityToken(superadmin));
    final before = (await allCenters()).length;

    await expectLater(
      centers.create(
        const NewCenter(
          tradeName: 'Prueba de integración del panel',
          countryCode: 'ZZ',
          ownerName: 'Prueba de integración',
          ownerEmail: 'prueba-panel@integracion.test',
        ),
      ),
      failsWith(CentersFailureReason.countryUnknown),
    );
    // El correo de la dueña del centro de ejemplo ya administra un centro.
    await expectLater(
      centers.create(
        NewCenter(
          tradeName: 'Prueba de integración del panel',
          countryCode: 'PE',
          ownerName: 'Prueba de integración',
          ownerEmail: owner['email'] as String,
        ),
      ),
      failsWith(CentersFailureReason.emailTaken),
    );

    expect((await allCenters()).length, before);
  });

  test('un centro por dentro: lo que se lee de él', () async {
    await session.open(await identityToken(superadmin));

    final detail = await center.detail(sampleId);
    expect(detail.tradeName, sampleCenter['tradeName']);
    expect(detail.countryCode, 'PE');
    expect(detail.currency, 'PEN');
    expect(detail.locale, 'es-PE');
    expect(detail.createdOn.isBefore(DateTime.now()), isTrue);

    // Sus tipos tienen nombre en la plataforma.
    final names = await center.centerTypeNames();
    expect(names, isNotEmpty);
    expect(detail.centerTypes.every(names.containsKey), isTrue);

    final usage = await center.usage(sampleId);
    expect(usage.staff, greaterThan(0));
    expect(usage.currency, 'PEN');
    expect(usage.monthStart.day, 1);

    // Quien lo administra: su dueña, con el correo con el que entra.
    final people = await center.administrators(sampleId);
    final ownerAccess = people.singleWhere(
      (person) => person.loginEmail == owner['email'],
    );
    expect(ownerAccess.active, isTrue);
    expect(ownerAccess.fullName, isNotEmpty);
  });

  test(
    'sus datos y sus fechas se guardan enteros, y se dejan como estaban',
    () async {
      await session.open(await identityToken(superadmin));
      final before = await center.detail(sampleId);
      final original = CenterData.of(before);

      try {
        await center.update(
          sampleId,
          CenterData(
            tradeName: original.tradeName,
            ownerName: original.ownerName,
            ownerEmail: original.ownerEmail,
            // Sin teléfono: lo que no va, queda vacío.
            trialEndsOn: original.trialEndsOn,
            paidUntil: DateTime(2027, 1, 31),
            notes: ' Prueba de integración del panel ',
          ),
        );
        final changed = await center.detail(sampleId);
        expect(changed.paidUntil, DateTime(2027, 1, 31));
        expect(changed.notes, 'Prueba de integración del panel');
        expect(changed.ownerPhone, isNull);
        expect(changed.trialEndsOn, before.trialEndsOn);
        expect(changed.tradeName, before.tradeName);
      } finally {
        await center.update(sampleId, original);
      }

      final after = await center.detail(sampleId);
      expect(after.paidUntil, before.paidUntil);
      expect(after.notes, before.notes);
      expect(after.ownerPhone, before.ownerPhone);
      expect(after.trialEndsOn, before.trialEndsOn);
    },
  );

  test('su estado y sus módulos se cambian, y se dejan como estaban', () async {
    await session.open(await identityToken(superadmin));
    final before = await center.detail(sampleId);
    final other = before.status == CenterStatus.suspended
        ? CenterStatus.active
        : CenterStatus.suspended;

    try {
      await center.changeStatus(sampleId, other);
      expect((await center.detail(sampleId)).status, other);
      // Y la lista ya lo trae en ese estado.
      final found = await centers.search(status: other, text: '', page: 0);
      expect(found.rows.map((row) => row.id), contains(sampleId));
    } finally {
      await center.changeStatus(sampleId, before.status);
    }
    expect((await center.detail(sampleId)).status, before.status);

    // Un módulo que tiene encendido: se apaga y se vuelve a encender. Uno que nunca ha
    // tenido no se toca, porque apagarlo después no lo dejaría igual que estaba.
    for (final module in before.modules.take(1)) {
      try {
        await center.setModule(sampleId, module, enabled: false);
        expect(
          (await center.detail(sampleId)).modules,
          isNot(contains(module)),
        );
      } finally {
        await center.setModule(sampleId, module, enabled: true);
      }
    }
    expect((await center.detail(sampleId)).modules, before.modules);
  });

  test('el acceso de quien no administra ese centro no se toca', () async {
    await session.open(await identityToken(superadmin));
    final before = await center.administrators(sampleId);
    final ownerAccess = before.singleWhere(
      (person) => person.loginEmail == owner['email'],
    );

    // Un correo que no es de nadie de ese centro.
    await expectLater(
      center.reissueInvitation(sampleId, 'nadie-del-centro@integracion.test'),
      failsWith(CentersFailureReason.administratorGone),
    );
    // Alguien que no existe.
    await expectLater(
      center.changeLoginEmail(
        sampleId,
        '00000000-0000-7000-8000-000000000000',
        'prueba-panel@integracion.test',
      ),
      failsWith(CentersFailureReason.administratorGone),
    );
    // El correo que ya tiene no es un cambio: ni cambia nada ni se le invita.
    await center.changeLoginEmail(
      sampleId,
      ownerAccess.employeeId,
      (owner['email'] as String).toUpperCase(),
    );

    final after = await center.administrators(sampleId);
    expect(
      after.map((person) => (person.employeeId, person.loginEmail)),
      before.map((person) => (person.employeeId, person.loginEmail)),
    );
  });

  Matcher rejectsWith(OfferingFailureReason reason) =>
      throwsA(isA<OfferingFailure>().having((f) => f.reason, 'reason', reason));

  test('los tipos de centro: se leen, se guardan y se reordenan', () async {
    await session.open(await identityToken(superadmin));
    final container = ProviderContainer(
      retry: noRetry,
      overrides: [
        centerTypesGatewayProvider.overrideWithValue(
          CenterTypesApiGateway(client),
        ),
      ],
    );
    addTearDown(container.dispose);
    // Alguien mirando, para que el estado no se suelte entre una llamada y otra.
    container.listen(centerTypesControllerProvider, (_, _) {});
    final controller = container.read(centerTypesControllerProvider.notifier);
    List<String> codes() => [
      for (final type in container.read(centerTypesControllerProvider).value!)
        type.code,
    ];

    final before = await container.read(centerTypesControllerProvider.future);
    expect(before.length, greaterThanOrEqualTo(2));
    // El centro de ejemplo se dedica a algo que está en la lista.
    final detail = await center.detail(sampleId);
    expect(before.map((type) => type.code), containsAll(detail.centerTypes));
    final first = before.first;
    final last = before.last;

    // Guardarlo tal como está no cambia nada, tampoco su sitio.
    await controller.change(last.code, last.data);
    final same = container.read(centerTypesControllerProvider).value!.last;
    expect(same.code, last.code);
    expect(same.order, last.order);
    expect(same.data.name, last.data.name);
    expect(same.data.modules, last.data.modules);
    expect(same.active, last.active);

    // Con el nombre de otro, no.
    await expectLater(
      controller.change(
        last.code,
        CenterTypeData(
          name: first.data.name.toUpperCase(),
          modules: last.data.modules,
          active: last.active,
        ),
      ),
      rejectsWith(OfferingFailureReason.nameTaken),
    );

    // Sube un puesto y vuelve a bajar.
    final order = [for (final type in before) type.code];
    try {
      await controller.move(last.code, up: true);
      expect(codes(), [
        ...order.take(order.length - 2),
        last.code,
        order[order.length - 2],
      ]);
    } finally {
      if (codes().last != last.code) {
        await controller.move(last.code, up: false);
      }
    }
    expect(codes(), order);
    expect(
      container.read(centerTypesControllerProvider).value!.last.data.name,
      last.data.name,
    );
  });

  test('el vocabulario: se lee, se guarda y se reordena', () async {
    await session.open(await identityToken(superadmin));
    final container = ProviderContainer(
      retry: noRetry,
      overrides: [
        clientTermsGatewayProvider.overrideWithValue(
          ClientTermsApiGateway(client),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(clientTermsControllerProvider, (_, _) {});
    final controller = container.read(clientTermsControllerProvider.notifier);
    List<String> codes() => [
      for (final term in container.read(clientTermsControllerProvider).value!)
        term.code,
    ];

    final before = await container.read(clientTermsControllerProvider.future);
    expect(before.length, greaterThanOrEqualTo(2));
    final first = before.first;
    final last = before.last;

    await controller.change(last.code, last.data);
    final same = container.read(clientTermsControllerProvider).value!.last;
    expect(same.code, last.code);
    expect(same.order, last.order);
    expect(same.data.singular, last.data.singular);
    expect(same.data.plural, last.data.plural);
    expect(same.data.feminine, last.data.feminine);
    expect(same.active, last.active);

    // Con el singular de otro, no.
    await expectLater(
      controller.change(
        last.code,
        ClientTermData(
          singular: first.data.singular,
          plural: last.data.plural,
          feminine: last.data.feminine,
          active: last.active,
        ),
      ),
      rejectsWith(OfferingFailureReason.nameTaken),
    );

    final order = [for (final term in before) term.code];
    try {
      await controller.move(last.code, up: true);
      expect(codes(), [
        ...order.take(order.length - 2),
        last.code,
        order[order.length - 2],
      ]);
    } finally {
      if (codes().last != last.code) {
        await controller.move(last.code, up: false);
      }
    }
    expect(codes(), order);
  });

  test(
    'el catálogo base: se lee, y guardarlo tal cual lo deja igual',
    () async {
      await session.open(await identityToken(superadmin));
      final catalogs = BaseCatalogsApiGateway(client);
      List<String> flat(BaseCatalog catalog) => [
        for (final category in catalog.categories)
          for (final service in category.services)
            '${category.name} / ${service.name} / ${service.minutes}',
      ];

      final countries = await catalogs.countries();
      expect(
        countries.singleWhere((country) => country.code == 'PE').name,
        'Perú',
      );
      final before = await catalogs.list('PE');
      final catalog = before.firstWhere((catalog) => catalog.serviceCount > 0);
      final types = await CenterTypesApiGateway(client).list();
      final type = types.singleWhere((type) => type.code == catalog.centerType);

      await catalogs.save('PE', catalog, name: type.data.name);

      final after = await catalogs.list('PE');
      final saved = after.singleWhere(
        (other) => other.centerType == catalog.centerType,
      );
      expect(flat(saved), flat(catalog));
      expect(saved.active, catalog.active);
      expect(after.length, before.length);

      // De un tipo de centro o de un país que no existen, no.
      await expectLater(
        catalogs.save(
          'PE',
          BaseCatalog(
            centerType: 'NO_EXISTE_ESE_TIPO',
            categories: catalog.categories,
          ),
          name: 'Prueba de integración del panel',
        ),
        rejectsWith(OfferingFailureReason.invalid),
      );
      await expectLater(
        catalogs.save('ZZ', catalog, name: type.data.name),
        rejectsWith(OfferingFailureReason.invalid),
      );
      expect((await catalogs.list('PE')).length, before.length);
    },
  );

  test('los textos base: se leen, y lo que no vale no se publica', () async {
    await session.open(await identityToken(superadmin));
    final texts = BaseTextsApiGateway(client);

    final before = await texts.list('PE');
    final consents = before
        .where((text) => text.kind == TemplateKind.consent)
        .toList();
    final questionnaire = before.firstWhere((text) => text.kind.questionnaire);
    expect(consents.length, greaterThanOrEqualTo(2));
    expect(consents.first.content.body, isNotEmpty);
    expect(consents.first.content.questions, isEmpty);
    expect(questionnaire.content.questions, isNotEmpty);
    expect(questionnaire.version, greaterThanOrEqualTo(1));

    // Guardar su nombre y su uso tal como están no cambia nada.
    final consent = consents.first;
    await texts.update(consent.id, name: consent.name, active: consent.active);
    // Con el nombre de otro de su clase, no.
    await expectLater(
      texts.update(consent.id, name: consents[1].name, active: consent.active),
      rejectsWith(OfferingFailureReason.nameTaken),
    );
    await expectLater(
      texts.create('PE', TemplateKind.consent, consent.name, consent.content),
      rejectsWith(OfferingFailureReason.nameTaken),
    );
    // Un consentimiento sin texto, o un cuestionario sin preguntas, no se publican.
    await expectLater(
      texts.publish(consent.id, const TemplateContent()),
      rejectsWith(OfferingFailureReason.invalid),
    );
    await expectLater(
      texts.publish(
        questionnaire.id,
        const TemplateContent(body: 'Solo una introducción.'),
      ),
      rejectsWith(OfferingFailureReason.invalid),
    );

    final after = await texts.list('PE');
    expect(
      after.map((text) => (text.id, text.name, text.active, text.version)),
      before.map((text) => (text.id, text.name, text.active, text.version)),
    );
  });

  test('la versión mínima de la app: se lee y solo vale una versión', () async {
    await session.open(await identityToken(superadmin));
    final versions = AppVersionsApiGateway(client);

    final before = await versions.list();
    expect(before.map((version) => version.kind), [
      AppKind.tablet,
      AppKind.web,
    ]);
    for (final version in before) {
      expect(AppVersion.valid(version.minimum), isTrue);
    }

    // Guardar la que ya tiene no cambia nada para ninguna tablet; lo que no es una
    // versión no se guarda.
    final tablet = before.first;
    await versions.setMinimum(tablet.kind, tablet.minimum);
    await expectLater(
      versions.setMinimum(tablet.kind, '1.4'),
      throwsA(
        isA<PlatformFailure>().having(
          (failure) => failure.reason,
          'reason',
          PlatformFailureReason.invalid,
        ),
      ),
    );
    expect((await versions.list()).first.minimum, tablet.minimum);
  });

  test('sin sesión el servidor no responde, y el panel se entera', () async {
    var expired = 0;
    final subscription = session.expired.listen((_) => expired++);
    addTearDown(subscription.cancel);

    await expectLater(
      centers.search(status: null, text: '', page: 0),
      failsWith(CentersFailureReason.unexpected),
    );
    await Future<void>.delayed(Duration.zero);
    expect(expired, 1);
  });
}
