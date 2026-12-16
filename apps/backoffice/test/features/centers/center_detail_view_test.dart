import 'package:embed_backoffice/core/today.dart';
import 'package:embed_backoffice/features/centers/application/centers_ports.dart';
import 'package:embed_backoffice/features/centers/domain/model/center_administrator.dart';
import 'package:embed_backoffice/features/centers/domain/model/center_deletion_preview.dart';
import 'package:embed_backoffice/features/centers/domain/model/center_detail.dart';
import 'package:embed_backoffice/features/centers/domain/model/center_row.dart';
import 'package:embed_backoffice/features/centers/domain/model/center_status.dart';
import 'package:embed_backoffice/features/centers/domain/model/center_usage.dart';
import 'package:embed_backoffice/features/centers/domain/model/centers_failure.dart';
import 'package:embed_backoffice/features/centers/presentation/centers_screen.dart';
import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/pickers/date_picker.dart';
import 'package:embed_shared/ui/widgets/side_panel.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:embed_shared/api/no_retry.dart';

import '../../support/fake_center_gateway.dart';
import '../../support/fake_centers_gateway.dart';
import '../../support/panel_harness.dart';

CenterDetail _lumiere({
  CenterStatus status = CenterStatus.trial,
  DateTime? trialEndsOn,
  bool keepsTrialEnd = true,
  DateTime? paidUntil,
  Set<CenterModule> modules = const {CenterModule.clinicalRecord},
  List<String> centerTypes = const ['AESTHETIC', 'MEDICAL_AESTHETIC'],
  String? legalName = 'Lumière Estética S.A.C.',
}) => CenterDetail(
  id: 'lumiere',
  tradeName: 'Estética Lumière',
  status: status,
  countryCode: 'PE',
  currency: 'PEN',
  locale: 'es-PE',
  createdOn: DateTime(2026, 11, 12, 9, 30),
  trialEndsOn: keepsTrialEnd ? trialEndsOn ?? DateTime(2026, 11, 24) : null,
  paidUntil: paidUntil,
  ownerName: 'Carla Núñez',
  ownerEmail: 'carla@lumiere.test',
  ownerPhone: '+51987654321',
  notes: 'Viene recomendada.',
  legalName: legalName,
  taxId: legalName == null ? null : '20601234567',
  centerTypes: centerTypes,
  billingMode: BillingMode.external,
  modules: modules,
);

const _carla = CenterAdministrator(
  employeeId: 'carla',
  fullName: 'Carla Núñez',
  loginEmail: 'carla@lumiere.test',
  active: true,
  invitationPending: true,
);
final _marco = CenterAdministrator(
  employeeId: 'marco',
  fullName: 'Marco Díaz',
  loginEmail: 'marco@lumiere.test',
  active: true,
  invitationPending: false,
  lastLoginAt: DateTime(2026, 11, 20, 18, 42),
);
CenterDeletionPreview _deletion({DateTime? lastFullExportAt}) =>
    CenterDeletionPreview(
      tradeName: 'Estética Lumière',
      clients: 212,
      appointments: 1480,
      sales: 963,
      signedDocuments: 57,
      photos: 34,
      devices: 1,
      lastFullExportAt: lastFullExportAt,
      accounts: const [
        DeletionAccount(
          email: 'carla@lumiere.test',
          fullName: 'Carla Núñez',
          kept: false,
        ),
        DeletionAccount(
          email: 'marco@embed.test',
          fullName: 'Marco Díaz',
          kept: true,
        ),
      ],
    );

const _former = CenterAdministrator(
  employeeId: 'rosa',
  fullName: 'Rosa Lema',
  loginEmail: 'rosa@lumiere.test',
  active: false,
  invitationPending: false,
);

void main() {
  setUpAll(loadPanelFonts);

  late FakeCentersGateway list;
  late FakeCenterGateway gateway;

  /// Abre la lista y, tocando su fila, el centro.
  Future<void> open(
    WidgetTester tester, {
    CenterDetail? center,
    List<CenterAdministrator>? people,
    bool superadmin = true,
    Set<String> takenEmails = const {},
    CenterDeletionPreview? deletion,
    bool enter = true,
  }) async {
    useDesktopScreen(tester);
    final detail = center ?? _lumiere();
    list = FakeCentersGateway(
      rows: [
        CenterRow(
          id: detail.id,
          tradeName: detail.tradeName,
          status: detail.status,
          ownerName: detail.ownerName,
          ownerEmail: detail.ownerEmail,
          trialEndsOn: detail.trialEndsOn,
          paidUntil: detail.paidUntil,
        ),
        CenterRow(
          id: 'patio',
          tradeName: 'Barbería El Patio',
          status: CenterStatus.active,
          ownerEmail: 'diego@elpatio.test',
          paidUntil: DateTime(2026, 12, 31),
        ),
      ],
      availableCountries: const [peru],
    );
    gateway = FakeCenterGateway(
      center: detail,
      people: people ?? [_carla, _marco],
      list: list,
      takenEmails: takenEmails,
      deletion: deletion ?? _deletion(),
      usageNow: CenterUsage(
        staff: 6,
        devices: 1,
        monthStart: DateTime(2026, 11),
        appointments: 148,
        sales: 96,
        salesAmount: 12480,
        currency: 'PEN',
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        retry: noRetry,
        overrides: [
          centersGatewayProvider.overrideWithValue(list),
          centerGatewayProvider.overrideWithValue(gateway),
          todayProvider.overrideWithValue(DateTime(2026, 11, 21)),
          datePickerProvider.overrideWithValue(
            (
              context, {
              required title,
              required initial,
              required first,
            }) async => DateTime(2027, 1, 15),
          ),
        ],
        child: inPanel(CentersScreen(superadmin: superadmin)),
      ),
    );
    await tester.pumpAndSettle();
    if (enter) {
      await tester.tap(find.text(detail.tradeName));
      await tester.pumpAndSettle();
    }
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  StatusTone toneOf(WidgetTester tester, String label) =>
      tester.widget<StatusTag>(find.widgetWithText(StatusTag, label)).tone;

  Color? colorOf(WidgetTester tester, String text) =>
      tester.widget<Text>(find.text(text)).style?.color;

  /// La fila «qué · cuánto» que lleva ese rótulo.
  Finder fact(String label) =>
      find.ancestor(of: find.text(label), matching: find.byType(Row)).first;

  Finder inFact(String label, String text) =>
      find.descendant(of: fact(label), matching: find.text(text));

  Finder field(String label) => find.widgetWithText(TextField, label);

  bool isOn(WidgetTester tester, CenterModule module) =>
      tester.widget<Switch>(find.byKey(ValueKey(module))).value;

  group('abrir un centro', () {
    testWidgets('se entra por su fila y se vuelve a la lista como estaba', (
      tester,
    ) async {
      await open(tester, enter: false);
      await tester.tap(find.text('En prueba').first);
      await tester.pumpAndSettle();
      expect(find.text('Barbería El Patio'), findsNothing);

      await tester.tap(find.text('Estética Lumière'));
      await tester.pumpAndSettle();

      expect(find.text('Perú · PEN · Alta el 12 nov 2026'), findsOneWidget);
      // La lista no se ve, pero sigue ahí.
      expect(find.text('Nuevo centro'), findsNothing);

      await tester.tap(find.widgetWithText(TextButton, 'Centros'));
      await tester.pumpAndSettle();

      expect(find.text('Nuevo centro'), findsOneWidget);
      expect(find.text('Barbería El Patio'), findsNothing);
      expect(find.text('1 centro'), findsOneWidget);
    });

    testWidgets('si no carga, se dice y se puede reintentar', (tester) async {
      await open(tester, enter: false);
      gateway.detailFailure = const CentersFailure(
        CentersFailureReason.unreachable,
      );
      await tester.tap(find.text('Estética Lumière'));
      // El proveedor reintenta solo: no se espera a que se quede quieto.
      await tester.pump();
      await tester.pump();

      expect(find.text('No se ha podido cargar el centro.'), findsOneWidget);

      gateway.detailFailure = null;
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();

      expect(find.text('Puede hacer todo.'), findsOneWidget);
    });
  });

  group('estado y fechas', () {
    testWidgets('dice qué puede hacer, y lo que vence pronto lleva etiqueta', (
      tester,
    ) async {
      await open(tester);

      expect(find.text('Puede hacer todo.'), findsOneWidget);
      expect(toneOf(tester, 'En prueba'), StatusTone.info);
      expect(toneOf(tester, 'Vence en 3 días'), StatusTone.attention);
      expect(
        colorOf(tester, 'En prueba hasta el 24 nov 2026'),
        AppColors.inkMuted,
      );
      expect(inFact('Fin de la prueba', '24 nov 2026'), findsOneWidget);
      expect(inFact('Pagado hasta', 'Sin fecha'), findsOneWidget);
    });

    testWidgets('el estado se cambia confirmando, y se dice qué podrá hacer', (
      tester,
    ) async {
      await open(tester);

      await tap(tester, find.widgetWithText(OutlinedButton, 'Suspender'));

      expect(find.text('Suspender Estética Lumière'), findsOneWidget);
      expect(
        find.textContaining('no podrá crear citas, ventas ni cambios'),
        findsOneWidget,
      );
      // Todavía no ha cambiado nada.
      expect(gateway.center.status, CenterStatus.trial);

      await tap(tester, find.widgetWithText(FilledButton, 'Suspender'));

      expect(gateway.center.status, CenterStatus.suspended);
      expect(toneOf(tester, 'Suspendido'), StatusTone.critical);
      expect(find.textContaining('Solo puede consultar'), findsOneWidget);
      // Suspendido ya no cuenta la prueba: su fecha no se enseña.
      expect(find.text('Fin de la prueba'), findsNothing);

      // Y la lista de la que se viene ya lo trae.
      await tester.tap(find.widgetWithText(TextButton, 'Centros'));
      await tester.pumpAndSettle();
      expect(find.text('Nuevo centro'), findsOneWidget);
      expect(find.text('Suspendido'), findsOneWidget);
    });

    testWidgets('confirmar se puede dejar, y no cambia nada', (tester) async {
      await open(tester);

      await tap(tester, find.widgetWithText(TextButton, 'Bloquear'));
      expect(find.text('Bloquear Estética Lumière'), findsOneWidget);
      expect(find.textContaining('casos excepcionales'), findsOneWidget);

      await tap(tester, find.widgetWithText(TextButton, 'Cancelar'));

      expect(gateway.center.status, CenterStatus.trial);
      expect(find.text('Puede hacer todo.'), findsOneWidget);
    });

    testWidgets('a prueba solo se vuelve si conserva cuándo acaba', (
      tester,
    ) async {
      await open(tester, center: _lumiere(status: CenterStatus.active));
      expect(find.text('Volver a prueba'), findsOneWidget);
      // Activo no se ofrece a sí mismo.
      expect(find.widgetWithText(FilledButton, 'Activar'), findsNothing);

      await tap(tester, find.text('Volver a prueba'));
      expect(
        find.text(
          'Podrá hacer todo, y vuelve a contar el fin de su prueba: 24 nov 2026.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('sin fecha de fin de prueba no se ofrece volver a ella', (
      tester,
    ) async {
      await open(
        tester,
        center: _lumiere(status: CenterStatus.active, keepsTrialEnd: false),
      );

      expect(find.text('Volver a prueba'), findsNothing);
      expect(find.widgetWithText(OutlinedButton, 'Suspender'), findsOneWidget);
    });

    testWidgets('si el cambio de estado no sale, se dice y sigue como estaba', (
      tester,
    ) async {
      await open(tester);
      gateway.changeFailure = const CentersFailure(
        CentersFailureReason.unexpected,
      );

      await tap(tester, find.widgetWithText(FilledButton, 'Activar'));
      await tap(tester, find.widgetWithText(FilledButton, 'Activar'));

      expect(find.text('No se ha podido cambiar el estado.'), findsOneWidget);
      expect(gateway.center.status, CenterStatus.trial);
    });

    testWidgets('las fechas se cambian cada una por su lado', (tester) async {
      await open(tester);

      await tap(
        tester,
        find.descendant(
          of: fact('Fin de la prueba'),
          matching: find.text('Cambiar'),
        ),
      );
      expect(gateway.center.trialEndsOn, DateTime(2027, 1, 15));
      expect(inFact('Fin de la prueba', '15 ene 2027'), findsOneWidget);
      // Lo demás se guarda como estaba.
      expect(gateway.center.ownerPhone, '+51987654321');
      expect(gateway.center.notes, 'Viene recomendada.');

      await tap(tester, find.text('Poner una fecha'));
      expect(gateway.center.paidUntil, DateTime(2027, 1, 15));

      await tap(tester, find.text('Quitarla'));
      expect(gateway.center.paidUntil, isNull);
      expect(gateway.center.trialEndsOn, DateTime(2027, 1, 15));
      expect(inFact('Pagado hasta', 'Sin fecha'), findsOneWidget);
    });

    testWidgets('en un centro activo, el pago vencido lleva su etiqueta', (
      tester,
    ) async {
      await open(
        tester,
        center: _lumiere(
          status: CenterStatus.active,
          paidUntil: DateTime(2026, 11, 10),
        ),
      );

      expect(toneOf(tester, 'Activo'), StatusTone.positive);
      expect(toneOf(tester, 'Pago vencido'), StatusTone.critical);
      expect(find.text('Pagado hasta el 10 nov 2026'), findsOneWidget);
      // La etiqueta ya lo dice: la fecha no va de color.
      expect(
        tester.widget<Text>(inFact('Pagado hasta', '10 nov 2026')).style?.color,
        isNot(AppColors.danger),
      );
    });

    testWidgets(
      'soporte ve lo mismo, pero no cambia estado, módulos ni acceso',
      (tester) async {
        await open(tester, superadmin: false);

        expect(find.widgetWithText(FilledButton, 'Activar'), findsNothing);
        expect(find.text('Bloquear'), findsNothing);
        expect(
          find.text('Cambiar el estado es cosa de superadmin.'),
          findsOneWidget,
        );
        expect(
          tester
              .widget<Switch>(
                find.byKey(const ValueKey(CenterModule.clinicalRecord)),
              )
              .onChanged,
          isNull,
        );
        expect(find.text('Reenviar la invitación'), findsNothing);
        expect(find.text('Cambiar el correo'), findsNothing);
        // Las fechas y los datos sí.
        expect(find.text('Poner una fecha'), findsOneWidget);
        expect(find.text('Editar'), findsOneWidget);
      },
    );
  });

  group('datos del centro', () {
    testWidgets('se editan a un lado, y sus fechas no se tocan', (
      tester,
    ) async {
      await open(tester);

      await tap(tester, find.text('Editar'));
      await tester.enterText(field('Nombre comercial'), ' Lumière Estética ');
      await tester.enterText(field('Teléfono, con prefijo (opcional)'), '');
      await tester.pumpAndSettle();
      await tap(tester, find.widgetWithText(FilledButton, 'Guardar'));

      expect(gateway.center.tradeName, 'Lumière Estética');
      expect(gateway.center.ownerPhone, isNull);
      expect(gateway.center.trialEndsOn, DateTime(2026, 11, 24));
      // Se ha cerrado, y el centro ya se llama así.
      expect(find.widgetWithText(FilledButton, 'Guardar'), findsNothing);
      expect(find.text('Lumière Estética'), findsNWidgets(2));
      expect(inFact('Teléfono', 'Sin anotar'), findsOneWidget);
    });

    testWidgets('sin nombre o con un correo que no vale no se guarda', (
      tester,
    ) async {
      await open(tester);
      await tap(tester, find.text('Editar'));
      bool canSave() =>
          tester
              .widget<FilledButton>(
                find.widgetWithText(FilledButton, 'Guardar'),
              )
              .onPressed !=
          null;
      expect(canSave(), isTrue);

      await tester.enterText(field('Correo de contacto'), 'carla@lumiere');
      await tester.pump();
      expect(canSave(), isFalse);

      await tester.enterText(field('Correo de contacto'), 'carla@lumiere.pe');
      await tester.enterText(field('Nombre comercial'), '  ');
      await tester.pump();
      expect(canSave(), isFalse);
    });

    testWidgets(
      'lo que el centro ha puesto de sí, con sus tipos por su nombre',
      (tester) async {
        await open(tester);

        expect(
          inFact('Razón social', 'Lumière Estética S.A.C.'),
          findsOneWidget,
        );
        expect(
          inFact('A qué se dedica', 'Estética · Medicina estética'),
          findsOneWidget,
        );
        expect(
          inFact('Comprobantes', 'Los emite por su cuenta y anota el número'),
          findsOneWidget,
        );
      },
    );

    testWidgets('lo que el centro aún no ha puesto, se dice', (tester) async {
      await open(
        tester,
        center: _lumiere(legalName: null, centerTypes: const []),
      );

      expect(find.text('Todavía no lo ha puesto'), findsNWidgets(3));
    });
  });

  group('uso y módulos', () {
    testWidgets('el uso del mes, con el dinero como se escribe en su país', (
      tester,
    ) async {
      await open(tester);

      expect(find.text('USO · NOVIEMBRE'), findsOneWidget);
      expect(find.text('personas en el equipo'), findsOneWidget);
      expect(find.text('dispositivo vinculado'), findsOneWidget);
      expect(find.text('148'), findsOneWidget);
      expect(find.text('ventas · S/ 12,480.00'), findsOneWidget);
    });

    testWidgets('encender un módulo es inmediato; apagarlo se confirma', (
      tester,
    ) async {
      await open(tester);
      expect(isOn(tester, CenterModule.clinicalRecord), isTrue);
      expect(isOn(tester, CenterModule.clinicalPhotos), isFalse);
      // Cada módulo dice qué incluye.
      expect(
        find.textContaining('Cuestionario de salud, alertas'),
        findsOneWidget,
      );
      expect(find.textContaining('Fotos de antes y después'), findsOneWidget);

      await tap(
        tester,
        find.byKey(const ValueKey(CenterModule.clinicalPhotos)),
      );
      expect(gateway.center.modules, {
        CenterModule.clinicalRecord,
        CenterModule.clinicalPhotos,
      });
      expect(isOn(tester, CenterModule.clinicalPhotos), isTrue);

      await tap(
        tester,
        find.byKey(const ValueKey(CenterModule.clinicalRecord)),
      );
      expect(find.text('Apagar «Ficha clínica»'), findsOneWidget);
      // Las fotos están encendidas y se guardan en la ficha: se avisa de lo que pasa.
      expect(
        find.textContaining('Las fotos clínicas se quedan sin efecto'),
        findsOneWidget,
      );
      expect(gateway.center.modules, contains(CenterModule.clinicalRecord));

      await tap(tester, find.widgetWithText(FilledButton, 'Apagar'));
      // Las fotos no se apagan: siguen como estaban, pero se dice que no cuentan.
      expect(gateway.center.modules, {CenterModule.clinicalPhotos});
      expect(isOn(tester, CenterModule.clinicalRecord), isFalse);
      expect(isOn(tester, CenterModule.clinicalPhotos), isTrue);
      expect(
        find.text('Sin efecto mientras la ficha clínica esté apagada.'),
        findsOneWidget,
      );

      // Al encender la ficha otra vez, vuelven solas.
      await tap(
        tester,
        find.byKey(const ValueKey(CenterModule.clinicalRecord)),
      );
      expect(
        find.text('Sin efecto mientras la ficha clínica esté apagada.'),
        findsNothing,
      );
    });
  });

  group('quién entra a administrarlo', () {
    testWidgets('con qué correo entra cada quien y cuándo fue la última vez', (
      tester,
    ) async {
      await open(tester, people: [_carla, _marco, _former]);

      expect(toneOf(tester, 'Todavía no ha entrado'), StatusTone.attention);
      expect(
        find.text('Entró por última vez el 20 nov 2026 18:42'),
        findsOneWidget,
      );
      expect(
        find.text('Su ficha está desactivada en el centro: no puede entrar.'),
        findsOneWidget,
      );
      expect(toneOf(tester, 'Desactivada'), StatusTone.inactive);
      // La invitación, solo a quien aún no ha entrado; a quien no puede entrar, nada.
      expect(find.text('Reenviar la invitación'), findsOneWidget);
      expect(find.text('Cambiar el correo'), findsNWidgets(2));
    });

    testWidgets(
      'a quien se le cambia el correo vuelve a tener la invitación pendiente',
      (tester) async {
        await open(tester);

        await tap(tester, find.text('Cambiar el correo').last);
        await tester.enterText(field('Correo nuevo'), 'marco@lumiere.pe');
        await tester.pump();
        await tap(tester, find.text('Cambiar y enviar la invitación'));

        // Sigue entrando con su PIN, pero con el correo nuevo aún no.
        expect(
          find.text('Entró por última vez el 20 nov 2026 18:42'),
          findsOneWidget,
        );
        expect(
          toneOf(tester, 'Todavía no ha entrado con este correo'),
          StatusTone.attention,
        );
        expect(find.text('Reenviar la invitación'), findsNWidgets(2));
      },
    );

    testWidgets(
      'si ya ha entrado mientras tanto, se dice y se vuelve a pedir la lista',
      (tester) async {
        await open(tester);
        gateway
          ..changeFailure = const CentersFailure(
            CentersFailureReason.invitationAccepted,
          )
          ..people = [_marco];

        await tap(tester, find.text('Reenviar la invitación'));

        expect(
          find.text(
            'Ya ha entrado con su correo: no hace falta invitarla. Si olvida la contraseña, la recupera desde el acceso.',
          ),
          findsOneWidget,
        );
        expect(find.text('Reenviar la invitación'), findsNothing);
      },
    );

    testWidgets('se le reenvía la invitación', (tester) async {
      await open(tester);

      await tap(tester, find.text('Reenviar la invitación'));

      expect(gateway.reissued, ['carla@lumiere.test']);
      expect(
        find.text('Invitación enviada a carla@lumiere.test.'),
        findsOneWidget,
      );
    });

    testWidgets(
      'si ya no administra el centro, se dice y se vuelve a pedir la lista',
      (tester) async {
        await open(tester);
        gateway
          ..changeFailure = const CentersFailure(
            CentersFailureReason.administratorGone,
          )
          ..people = [_marco];

        await tap(tester, find.text('Reenviar la invitación'));

        expect(
          find.text('Esa persona ya no administra el centro.'),
          findsOneWidget,
        );
        // Su correo queda solo como el de contacto del centro: su fila ya no está.
        expect(find.text('carla@lumiere.test'), findsOneWidget);
        expect(find.text('marco@lumiere.test'), findsOneWidget);
      },
    );

    testWidgets(
      'cambiarle el correo cambia también el de contacto, si era el mismo',
      (tester) async {
        await open(tester);

        await tap(tester, find.text('Cambiar el correo').first);
        final submit = find.widgetWithText(
          FilledButton,
          'Cambiar y enviar la invitación',
        );
        bool canSubmit() =>
            tester.widget<FilledButton>(submit).onPressed != null;
        expect(canSubmit(), isFalse);
        expect(
          find.text('Cambiar también el correo de contacto del centro'),
          findsOneWidget,
        );

        // El que ya tiene no es un cambio.
        await tester.enterText(field('Correo nuevo'), 'Carla@lumiere.test');
        await tester.pump();
        expect(canSubmit(), isFalse);

        await tester.enterText(field('Correo nuevo'), ' Carla@Lumiere.pe ');
        await tester.pump();
        await tap(tester, submit);

        expect(gateway.people.first.loginEmail, 'carla@lumiere.pe');
        expect(gateway.center.ownerEmail, 'carla@lumiere.pe');
        expect(
          find.text(
            'Ahora entra con carla@lumiere.pe. Ahí le llega la invitación para poner su contraseña.',
          ),
          findsOneWidget,
        );
        expect(
          inFact('Correo de contacto', 'carla@lumiere.pe'),
          findsOneWidget,
        );
        expect(submit, findsNothing);
      },
    );

    testWidgets(
      'el de contacto no se toca si no era el mismo, o si no se quiere',
      (tester) async {
        await open(tester);

        // Marco no es el contacto del centro: no hay nada que preguntar.
        await tap(tester, find.text('Cambiar el correo').last);
        expect(
          find.text('Cambiar también el correo de contacto del centro'),
          findsNothing,
        );
        await tester.enterText(field('Correo nuevo'), 'marco@lumiere.pe');
        await tester.pump();
        await tap(tester, find.text('Cambiar y enviar la invitación'));
        expect(gateway.people.last.loginEmail, 'marco@lumiere.pe');
        expect(gateway.center.ownerEmail, 'carla@lumiere.test');

        // Carla sí, pero se desmarca.
        await tap(tester, find.text('Cambiar el correo').first);
        await tap(tester, find.byType(Checkbox));
        await tester.enterText(field('Correo nuevo'), 'carla@lumiere.pe');
        await tester.pump();
        await tap(tester, find.text('Cambiar y enviar la invitación'));
        expect(gateway.people.first.loginEmail, 'carla@lumiere.pe');
        expect(gateway.center.ownerEmail, 'carla@lumiere.test');
      },
    );

    testWidgets(
      'un correo con el que ya entra quien administra otro centro no vale',
      (tester) async {
        await open(tester, takenEmails: {'diego@elpatio.test'});

        await tap(tester, find.text('Cambiar el correo').first);
        await tester.enterText(field('Correo nuevo'), 'diego@elpatio.test');
        await tester.pump();
        await tap(tester, find.text('Cambiar y enviar la invitación'));

        expect(
          find.text(
            'Ese correo ya es el de quien administra otro centro. Usa otro correo.',
          ),
          findsOneWidget,
        );
        expect(gateway.people.first.loginEmail, 'carla@lumiere.test');
        expect(gateway.center.ownerEmail, 'carla@lumiere.test');
        // Sigue abierto, para poner otro.
        expect(field('Correo nuevo'), findsOneWidget);
      },
    );
  });

  group('eliminar el centro', () {
    const confirm = 'Eliminar definitivamente';
    final name = field('Escribe el nombre del centro');

    /// La cifra que lleva ese rótulo debajo, en el panel de eliminar.
    Finder figure(String count, String label) => find.descendant(
      of: find
          .ancestor(
            of: find.descendant(
              of: find.byType(SidePanel),
              matching: find.text(label),
            ),
            matching: find.byType(Column),
          )
          .first,
      matching: find.text(count),
    );

    bool canDelete(WidgetTester tester) =>
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, confirm))
            .onPressed !=
        null;

    testWidgets(
      'antes de eliminar se ve lo que tiene y qué pasa con cada cuenta',
      (tester) async {
        await open(tester);

        await tap(tester, find.text('Eliminar centro'));

        expect(find.text('Eliminar Estética Lumière'), findsOneWidget);
        for (final (count, label) in [
          ('212', 'clientes'),
          ('1480', 'citas'),
          ('963', 'ventas cobradas'),
          ('57', 'documentos firmados'),
          ('34', 'fotos'),
          ('1', 'dispositivo vinculado'),
        ]) {
          expect(figure(count, label), findsOneWidget, reason: label);
        }
        // La cuenta de la dueña se elimina; la de quien también entra al panel, no.
        expect(colorOf(tester, 'Se elimina'), AppColors.danger);
        expect(
          find.text('Se conserva: con ella se entra también al panel'),
          findsOneWidget,
        );
        expect(find.text('marco@embed.test'), findsOneWidget);
        // No se ha llevado nunca sus datos: se avisa.
        expect(
          find.textContaining('nunca se ha llevado la copia de sus datos'),
          findsOneWidget,
        );
        expect(canDelete(tester), isFalse);
        expect(gateway.deleted, isFalse);
      },
    );

    testWidgets('solo se elimina escribiendo su nombre, y vuelve a la lista', (
      tester,
    ) async {
      await open(tester);
      await tap(tester, find.text('Eliminar centro'));

      await tester.enterText(name, 'Estética');
      await tester.pump();
      expect(canDelete(tester), isFalse);

      // Ni las mayúsculas ni los espacios de los lados cuentan.
      await tester.enterText(name, ' estética lumière ');
      await tester.pump();
      expect(canDelete(tester), isTrue);
      await tap(tester, find.widgetWithText(FilledButton, confirm));

      expect(gateway.deleted, isTrue);
      // En la lista ya no está, y se dice cuál se ha eliminado.
      expect(find.text('Barbería El Patio'), findsOneWidget);
      expect(find.text('Estética Lumière'), findsNothing);
      expect(
        find.text('Estética Lumière se ha eliminado, con todo lo suyo.'),
        findsOneWidget,
      );
      expect(find.text(confirm), findsNothing);
    });

    testWidgets('se puede dejar sin eliminar nada', (tester) async {
      await open(tester);
      await tap(tester, find.text('Eliminar centro'));

      await tap(tester, find.text('Cancelar'));

      expect(find.text(confirm), findsNothing);
      expect(gateway.deleted, isFalse);
      expect(find.text('Eliminar centro'), findsOneWidget);
    });

    testWidgets('si se llevó sus datos, se dice cuándo y no se avisa', (
      tester,
    ) async {
      await open(
        tester,
        deletion: _deletion(lastFullExportAt: DateTime(2026, 11, 18, 10)),
      );
      await tap(tester, find.text('Eliminar centro'));

      expect(
        find.text(
          'Se llevó la copia de sus datos por última vez el 18 nov 2026.',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('nunca se ha llevado'), findsNothing);
    });

    testWidgets(
      'si falla a medias se dice, queda bloqueado y se puede repetir',
      (tester) async {
        await open(tester);
        await tap(tester, find.text('Eliminar centro'));
        await tester.enterText(name, 'Estética Lumière');
        await tester.pump();
        gateway.deleteFailure = const CentersFailure(
          CentersFailureReason.unexpected,
        );

        await tap(tester, find.widgetWithText(FilledButton, confirm));

        expect(
          find.text(
            'No se ha podido eliminar. Si se ha quedado a medias, el centro está '
            'bloqueado y conserva sus datos: vuelve a intentarlo.',
          ),
          findsOneWidget,
        );
        expect(toneOf(tester, 'Bloqueado'), StatusTone.critical);
        expect(gateway.deleted, isFalse);

        // Sigue abierto y con el nombre puesto: se repite sin más.
        gateway.deleteFailure = null;
        await tap(tester, find.widgetWithText(FilledButton, confirm));
        expect(gateway.deleted, isTrue);
        expect(
          find.text('Estética Lumière se ha eliminado, con todo lo suyo.'),
          findsOneWidget,
        );
      },
    );

    testWidgets('si ya no estaba, está eliminado', (tester) async {
      await open(tester);
      await tap(tester, find.text('Eliminar centro'));
      await tester.enterText(name, 'Estética Lumière');
      await tester.pump();
      // Un intento anterior tardó en responder, pero el servidor lo terminó.
      list.rows.removeWhere((row) => row.id == 'lumiere');
      gateway.deleteFailure = const CentersFailure(
        CentersFailureReason.centerGone,
      );

      await tap(tester, find.widgetWithText(FilledButton, confirm));

      expect(
        find.text('Estética Lumière se ha eliminado, con todo lo suyo.'),
        findsOneWidget,
      );
    });

    testWidgets('si no se sabe lo que tiene, no se puede eliminar', (
      tester,
    ) async {
      await open(tester);
      gateway.previewFailure = const CentersFailure(
        CentersFailureReason.unreachable,
      );

      await tap(tester, find.text('Eliminar centro'));

      expect(
        find.text('No se ha podido cargar lo que tiene el centro.'),
        findsOneWidget,
      );
      expect(find.text(confirm), findsNothing);

      gateway.previewFailure = null;
      await tap(tester, find.text('Reintentar'));
      expect(figure('212', 'clientes'), findsOneWidget);
      expect(find.text(confirm), findsOneWidget);
    });

    testWidgets('soporte no puede eliminar un centro', (tester) async {
      await open(tester, superadmin: false);

      expect(find.text('Eliminar centro'), findsNothing);
    });
  });
}
