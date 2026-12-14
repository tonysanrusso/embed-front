import 'dart:convert';
import 'dart:typed_data';

import 'package:embed_staff/core/files/file_picker.dart';
import 'package:embed_staff/core/files/file_saver.dart';
import 'package:embed_staff/core/files/image_picker.dart';
import 'package:embed_staff/core/printing/ticket_printing.dart';
import 'package:embed_staff/features/settings/application/settings_ports.dart';
import 'package:embed_staff/features/settings/domain/model/screen_lock.dart';
import 'package:embed_staff/features/settings/domain/model/accepted_method.dart';
import 'package:embed_staff/features/settings/domain/model/branch_contact.dart';
import 'package:embed_staff/features/settings/domain/model/business_data.dart';
import 'package:embed_staff/core/ui/money_text.dart';
import 'package:embed_staff/features/settings/domain/model/cash_rules.dart';
import 'package:embed_staff/features/settings/domain/model/catalog.dart';
import 'package:embed_staff/features/settings/domain/model/center_devices.dart';
import 'package:embed_staff/features/settings/domain/model/center_messages.dart';
import 'package:embed_staff/features/settings/domain/model/center_resources.dart';
import 'package:embed_staff/features/settings/domain/model/center_rules.dart';
import 'package:embed_staff/features/settings/domain/model/center_setup.dart';
import 'package:embed_staff/features/settings/domain/model/center_templates.dart';
import 'package:embed_staff/features/settings/domain/model/client_import.dart';
import 'package:embed_staff/features/settings/domain/model/data_exports.dart';
import 'package:embed_shared/ui/pickers/date_picker.dart';
import 'package:embed_staff/core/ui/pickers/time_picker.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';
import 'package:embed_staff/features/settings/domain/model/distinct_day.dart';
import 'package:embed_staff/features/settings/domain/model/report.dart';
import 'package:embed_staff/features/settings/presentation/widgets/own_schedule.dart';
import 'package:embed_staff/features/settings/presentation/widgets/team_roster.dart';
import 'package:embed_staff/features/settings/presentation/widgets/team_services_form.dart';
import 'package:embed_staff/features/settings/presentation/widgets/setup_pane.dart';
import 'package:embed_staff/features/settings/presentation/widgets/schedule_text.dart';
import 'package:embed_staff/features/settings/domain/model/session_notes.dart';
import 'package:embed_staff/features/settings/domain/model/settings_failure.dart';
import 'package:embed_staff/features/settings/domain/model/skip_reasons.dart';
import 'package:embed_staff/features/settings/domain/model/staff_exception.dart';
import 'package:embed_staff/features/settings/domain/model/staff_schedule.dart';
import 'package:embed_staff/features/settings/domain/model/team_member.dart';
import 'package:embed_staff/features/settings/domain/model/ticket_printer_setup.dart';
import 'package:embed_staff/features/settings/domain/model/week_hours.dart';
import 'package:embed_staff/features/settings/presentation/settings_screen.dart';
import 'package:embed_staff/features/settings/presentation/widgets/data_exports_pane.dart';
import 'package:embed_staff/features/settings/presentation/widgets/devices_pane.dart';
import 'package:embed_staff/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:embed_shared/api/no_retry.dart';

import '../../support/app_harness.dart';
import '../../support/fake_ticket_printing.dart';
import 'support/settings_fakes.dart';

/// El interruptor de «Atiende», en la ficha de alguien del equipo.
Finder attendsSwitch() => find.descendant(
  of: find.ancestor(of: find.text('Atiende'), matching: find.byType(Row)).first,
  matching: find.byType(Switch),
);

void main() {
  group('el horario de la semana', () {
    const morning = OpeningSlot(opens: 9 * 60, closes: 13 * 60);
    const afternoon = OpeningSlot(opens: 16 * 60, closes: 20 * 60);

    test('los periodos de un informe: su día, su semana o su mes', () {
      // Miércoles 18 de noviembre de 2026.
      final today = DateTime(2026, 11, 18);
      ReportPeriod of(ReportSpan span, DateTime day) =>
          ReportPeriod.of(span, day, today: today);

      // El de hoy se mira hasta hoy: lo que queda aún no ha pasado.
      final week = of(ReportSpan.week, today);
      expect(
        (week.from, week.end, week.to),
        (DateTime(2026, 11, 16), DateTime(2026, 11, 22), today),
      );
      final month = of(ReportSpan.month, today);
      expect(
        (month.from, month.end, month.to),
        (DateTime(2026, 11), DateTime(2026, 11, 30), today),
      );
      expect(of(ReportSpan.day, today).to, today);
      expect(week.ago(today: today), 0);
      // Y no tiene siguiente.
      expect(week.later(today: today), isNull);

      // El anterior está entero, y de él se vuelve al de hoy.
      final lastWeek = week.earlier(today: today)!;
      expect(
        (lastWeek.from, lastWeek.to),
        (DateTime(2026, 11, 9), DateTime(2026, 11, 15)),
      );
      expect(lastWeek.ago(today: today), 1);
      expect(lastWeek.later(today: today), week);
      expect(lastWeek.earlier(today: today)!.ago(today: today), isNull);

      // En enero, el mes anterior es diciembre del año pasado, entero.
      final january = ReportPeriod.of(
        ReportSpan.month,
        DateTime(2026, 1, 15),
        today: DateTime(2026, 1, 15),
      );
      final december = january.earlier(today: DateTime(2026, 1, 15))!;
      expect(
        (december.from, december.to),
        (DateTime(2025, 12), DateTime(2025, 12, 31)),
      );

      // Un domingo, la semana empezó el lunes y ya está entera.
      final sunday = DateTime(2026, 3);
      final ended = ReportPeriod.of(ReportSpan.week, sunday, today: sunday);
      expect((ended.from, ended.to), (DateTime(2026, 2, 23), sunday));

      // Unas fechas sueltas no acaban antes de empezar, ni pasan de un año.
      final range = ReportPeriod.range(today, DateTime(2026, 11));
      expect((range.from, range.to), (today, today));
      expect(range.earlier(today: today), isNull);
      expect(range.ago(today: today), isNull);
      expect(
        ReportPeriod.range(DateTime(2024, 1), today).to,
        DateTime(2024, 12, 31),
      );
    });

    test('una cifra dice cuánto ha cambiado, si hay con qué comparar', () {
      ReportMetric metric(double value, double previous) => ReportMetric(
        label: 'Ventas',
        unit: ReportUnit.count,
        value: value,
        previous: previous,
      );
      expect(metric(125, 100).change, 25);
      expect(metric(50, 100).change, -50);
      // De nada a algo no hay tanto por ciento que valga; ni si sigue igual.
      expect(metric(40, 0).change, isNull);
      expect(metric(40, 40).change, isNull);
    });

    test(
      'un día vale si sus tramos cierran después de abrir y no se pisan',
      () {
        expect(
          WeekHours({
            1: const [morning, afternoon],
          }).valid,
          isTrue,
        );
        // Dos tramos pueden tocarse.
        expect(
          WeekHours({
            1: const [morning, OpeningSlot(opens: 13 * 60, closes: 20 * 60)],
          }).valid,
          isTrue,
        );
        expect(
          WeekHours({
            1: const [morning, OpeningSlot(opens: 12 * 60, closes: 20 * 60)],
          }).valid,
          isFalse,
        );
        expect(
          WeekHours({
            1: const [OpeningSlot(opens: 600, closes: 600)],
          }).valid,
          isFalse,
        );
      },
    );

    test('los tramos se ordenan por hora, lleguen como lleguen', () {
      expect(
        WeekHours({
          1: const [afternoon, morning],
        }).slotsOf(1),
        const [morning, afternoon],
      );
    });

    test(
      'un día se abre como el primero que ya abre, o con el horario habitual',
      () {
        expect(
          WeekHours({
            2: const [morning],
          }).opening(5).slotsOf(5),
          const [morning],
        );
        expect(WeekHours(const {}).opening(1).slotsOf(1), const [
          OpeningSlot(opens: 9 * 60, closes: 18 * 60),
        ]);
      },
    );

    test('el tramo que se añade va después del último y cabe en el día', () {
      expect(
        slotsWithExtra(const [morning])!.last,
        const OpeningSlot(opens: 15 * 60, closes: 19 * 60),
      );
      // Si el día ya acaba casi a medianoche, no cabe otro.
      expect(
        slotsWithExtra(const [
          OpeningSlot(opens: 9 * 60, closes: 22 * 60 + 30),
        ]),
        isNull,
      );
    });

    test('los días distintos salen por fecha, sin los que ya pasaron', () {
      final days = DistinctDays(
        today: DateTime(2026, 11, 20),
        all: [
          DistinctDay.closure(
            id: 'b',
            from: DateTime(2027, 2, 1),
            to: DateTime(2027, 2, 15),
            reason: null,
          ),
          DistinctDay.hours(
            day: DateTime(2026, 12, 24),
            slots: const [morning],
            reason: null,
          ),
          DistinctDay.closure(
            id: 'a',
            from: DateTime(2026, 10, 1),
            to: DateTime(2026, 10, 2),
            reason: null,
          ),
          // Empezó ayer y acaba mañana: sigue vigente.
          DistinctDay.closure(
            id: 'c',
            from: DateTime(2026, 11, 19),
            to: DateTime(2026, 11, 21),
            reason: null,
          ),
        ],
      );

      expect(
        [for (final day in days.upcoming) day.closureId],
        ['c', null, 'b'],
      );
      expect(days.over(DateTime(2026, 11, 20))!.closureId, 'c');
      expect(days.over(DateTime(2026, 12, 24))!.closed, isFalse);
      expect(days.over(DateTime(2026, 12, 25)), isNull);
    });

    test('si un día con horario propio cae en un cierre, manda el cierre', () {
      final special = DistinctDay.hours(
        day: DateTime(2026, 12, 24),
        slots: const [morning],
        reason: null,
      );
      final days = DistinctDays(
        today: DateTime(2026, 11, 20),
        all: [
          special,
          DistinctDay.closure(
            id: 'obras',
            from: DateTime(2026, 12, 20),
            to: DateTime(2026, 12, 26),
            reason: null,
          ),
        ],
      );

      expect(days.over(DateTime(2026, 12, 24))!.closed, isTrue);
      expect(days.shadowed(special), isTrue);
    });
    test('copiar un día no abre los que estaban cerrados', () {
      final week = WeekHours({
        1: const [morning, afternoon],
        2: const [morning],
      }).copying(1);
      expect(week.slotsOf(2), const [morning, afternoon]);
      expect(week.opensOn(3), isFalse);
    });
  });

  group('las reglas de caja', () {
    CashRules rules({double percent = 10, int? months}) => CashRules(
      discountLimitPercent: percent,
      lateDeposit: LateDepositPolicy.retain,
      creditExpiryMonths: months,
    );

    test('valen con un descuento de 0 a 100 y un saldo que no caduca', () {
      expect(rules().valid, isTrue);
      expect(rules(percent: 0).valid, isTrue);
      expect(rules(percent: 100).valid, isTrue);
      expect(rules(percent: 100.5).valid, isFalse);
    });

    test('si el saldo caduca, es entre 1 mes y 120', () {
      expect(rules(months: 1).valid, isTrue);
      expect(rules(months: 120).valid, isTrue);
      expect(rules(months: 0).valid, isFalse);
      expect(rules(months: 121).valid, isFalse);
    });

    test('el único método que queda no se puede apagar', () {
      const cash = AcceptedMethod(
        id: 'a',
        name: 'Efectivo',
        enabled: true,
        cash: true,
      );
      const yape = AcceptedMethod(
        id: 'b',
        name: 'Yape',
        enabled: true,
        cash: false,
      );
      const plin = AcceptedMethod(
        id: 'c',
        name: 'Plin',
        enabled: false,
        cash: false,
      );
      expect([cash, plin].isLastEnabled(cash), isTrue);
      expect([cash, plin].isLastEnabled(plin), isFalse);
      expect([cash, yape, plin].isLastEnabled(cash), isFalse);
    });

    test(
      'la comisión de un cobro: su porcentaje y su fijo, nunca más que él',
      () {
        const fee = MethodFee(percent: 3.99, fixed: 0.3);
        expect(fee.of(100), closeTo(4.29, 0.0001));
        // 3,99 % de 59 son 2,3541: 2,35.
        expect(fee.of(59), closeTo(2.65, 0.0001));
        expect(fee.of(0.2), 0.2);
        expect(MethodFee.none.of(100), 0);
        expect(MethodFee.none.isNone, isTrue);
      },
    );
  });

  group('la impresora de tickets', () {
    test('su dirección es una IP o un nombre, sin puerto ni nada más', () {
      expect(TicketPrinterSetup.isHost('192.168.1.50'), isTrue);
      expect(TicketPrinterSetup.isHost('impresora-caja.local'), isTrue);
      expect(TicketPrinterSetup.isHost('192.168.1.50:9100'), isFalse);
      expect(TicketPrinterSetup.isHost('http://192.168.1.50'), isFalse);
      expect(TicketPrinterSetup.isHost('192.168.1.50 '), isFalse);
      expect(TicketPrinterSetup.isHost('-caja'), isFalse);
      expect(TicketPrinterSetup.isHost(''), isFalse);
      expect(TicketPrinterSetup.isHost('a' * 253), isTrue);
      expect(TicketPrinterSetup.isHost('a' * 254), isFalse);
    });

    test('dos son la misma si coinciden en todo', () {
      const printer = TicketPrinterSetup(
        roll: PrinterRoll.mm80,
        host: '192.168.1.50',
        printOnCharge: false,
      );
      expect(
        printer,
        const TicketPrinterSetup(
          roll: PrinterRoll.mm80,
          host: '192.168.1.50',
          printOnCharge: false,
        ),
      );
      expect(
        printer,
        isNot(
          const TicketPrinterSetup(
            roll: PrinterRoll.mm58,
            host: '192.168.1.50',
            printOnCharge: false,
          ),
        ),
      );
      expect(
        printer,
        isNot(
          const TicketPrinterSetup(
            roll: PrinterRoll.mm80,
            host: null,
            printOnCharge: false,
          ),
        ),
      );
    });
  });

  group('Ajustes', () {
    late FakeCashSettingsGateway gateway;
    late FakeBusinessGateway business;
    late FakeScheduleGateway schedule;
    late FakeTeamGateway team;
    late FakeStaffScheduleGateway staff;
    late FakeCatalogGateway catalog;
    late FakeResourcesGateway resources;
    late FakeDocumentsGateway documents;
    late FakeSessionNotesGateway notes;
    late FakeSkipReasonsGateway skips;
    late FakeCenterRulesGateway centerRules;
    late FakeMessagesGateway messages;
    late FakeDevicesGateway devices;
    late FakeDataExportsGateway exports;
    late FakeSetupGateway setup;
    late FakeClientImportGateway imports;
    late FakeReportsGateway reports;

    /// Lo que devuelve el selector de archivos: uno, `null` si se cierra sin elegir, o
    /// que no se puede leer.
    PickedFile? pickedFile;
    var fileUnreadable = false;
    List<String>? askedMimeTypes;

    /// Lo que se ha guardado fuera de la app, y lo que responde el «Guardar como»: `true`
    /// si se elige dónde, `false` si se cierra, `null` si el sistema falla.
    final savedFiles = <(String, String)>[];
    bool? saveAnswer = true;

    /// Lo que devuelve el selector de imágenes: una imagen, `null` si se cierra sin
    /// elegir, o que no se puede leer.
    Uint8List? pickedImage;
    var imageUnreadable = false;
    int? askedSide;

    /// La hora que devuelve el selector de horas la próxima vez que se abra.
    int? pickedTime;

    /// El día que devuelve el selector de fechas la próxima vez que se abra.
    DateTime? pickedDate;
    var scheduleChanged = 0;
    var methodsChanged = 0;
    var businessChanged = 0;
    var screenLockChanged = 0;

    /// Las veces que, desde otra sección, se ha pedido ver la copia de los datos.
    final dataExportsVisits = ValueNotifier(0);
    final setupVisits = ValueNotifier(0);
    final accountVisits = ValueNotifier(0);
    var teamChanged = 0;
    var catalogChanged = 0;

    /// Con qué imprime el dispositivo: como una tablet, o como un ordenador.
    late FakeTicketPrinting printing;

    Future<void> pumpSettings(
      WidgetTester tester, {
      bool admin = true,
      bool clinicalRecord = true,
      bool clinicalPhotos = true,
      bool computer = false,
      List<TaxOption> taxes = const [],
    }) async {
      useTabletScreen(tester);
      gateway = FakeCashSettingsGateway();
      printing = FakeTicketPrinting(needsHost: !computer);
      business = FakeBusinessGateway();
      schedule = FakeScheduleGateway();
      team = FakeTeamGateway();
      staff = FakeStaffScheduleGateway();
      catalog = FakeCatalogGateway()..taxes = taxes;
      resources = FakeResourcesGateway();
      documents = FakeDocumentsGateway();
      notes = FakeSessionNotesGateway();
      skips = FakeSkipReasonsGateway();
      centerRules = FakeCenterRulesGateway();
      messages = FakeMessagesGateway();
      devices = FakeDevicesGateway();
      exports = FakeDataExportsGateway();
      setup = FakeSetupGateway();
      imports = FakeClientImportGateway();
      reports = FakeReportsGateway();
      pickedFile = (name: 'clientas.xlsx', bytes: Uint8List(120));
      fileUnreadable = false;
      askedMimeTypes = null;
      savedFiles.clear();
      saveAnswer = true;
      pickedImage = null;
      imageUnreadable = false;
      askedSide = null;
      catalogChanged = 0;
      teamChanged = 0;
      pickedTime = null;
      pickedDate = null;
      scheduleChanged = 0;
      methodsChanged = 0;
      businessChanged = 0;
      screenLockChanged = 0;
      dataExportsVisits.value = 0;
      setupVisits.value = 0;
      await tester.pumpWidget(
        ProviderScope(
          retry: noRetry,
          overrides: [
            cashSettingsGatewayProvider.overrideWithValue(gateway),
            ticketPrintingProvider.overrideWithValue(printing),
            businessGatewayProvider.overrideWithValue(business),
            scheduleGatewayProvider.overrideWithValue(schedule),
            teamGatewayProvider.overrideWithValue(team),
            staffScheduleGatewayProvider.overrideWithValue(staff),
            catalogGatewayProvider.overrideWithValue(catalog),
            resourcesGatewayProvider.overrideWithValue(resources),
            documentsGatewayProvider.overrideWithValue(documents),
            sessionNotesGatewayProvider.overrideWithValue(notes),
            skipReasonsGatewayProvider.overrideWithValue(skips),
            centerRulesGatewayProvider.overrideWithValue(centerRules),
            messagesGatewayProvider.overrideWithValue(messages),
            devicesGatewayProvider.overrideWithValue(devices),
            dataExportsGatewayProvider.overrideWithValue(exports),
            setupGatewayProvider.overrideWithValue(setup),
            clientImportGatewayProvider.overrideWithValue(imports),
            reportsGatewayProvider.overrideWithValue(reports),
            filePickerProvider.overrideWithValue(({
              required mimeTypes,
              required maxBytes,
            }) async {
              askedMimeTypes = mimeTypes;
              if (fileUnreadable) {
                throw const FileNotRead();
              }
              return pickedFile;
            }),
            imagePickerProvider.overrideWithValue(({required maxSide}) async {
              askedSide = maxSide;
              if (imageUnreadable) {
                throw const ImageNotRead();
              }
              return pickedImage;
            }),
            fileSaverProvider.overrideWithValue(({
              required path,
              required name,
              required mimeType,
            }) async {
              final answer = saveAnswer;
              if (answer == null) {
                throw const FileNotSaved();
              }
              if (answer) {
                savedFiles.add((path, name));
              }
              return answer;
            }),
            // El selector de verdad es un diálogo del sistema: aquí basta con lo que elige.
            timePickerProvider.overrideWithValue(
              (context, minute) async => pickedTime,
            ),
            datePickerProvider.overrideWithValue(
              (
                context, {
                required title,
                required initial,
                required first,
              }) async => pickedDate,
            ),
          ],
          child: inApp(
            Material(
              child: ListenableBuilder(
                listenable: Listenable.merge([
                  dataExportsVisits,
                  setupVisits,
                  accountVisits,
                ]),
                builder: (context, _) => SettingsScreen(
                  dataExportsVisits: dataExportsVisits.value,
                  setupVisits: setupVisits.value,
                  accountVisits: accountVisits.value,
                  admin: admin,
                  account: const Text('Lo de mi cuenta'),
                  onBusinessChanged: () => businessChanged++,
                  screenLock: const ScreenLock(minutes: 3, onScreenOff: true),
                  onScreenLockChanged: () => screenLockChanged++,
                  onScheduleChanged: () => scheduleChanged++,
                  clinicalRecord: clinicalRecord,
                  clinicalPhotos: clinicalPhotos,
                  onTeamChanged: () => teamChanged++,
                  currency: 'PEN',
                  onCatalogChanged: () => catalogChanged++,
                  onPaymentMethodsChanged: () => methodsChanged++,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    /// Abre «Caja y métodos de pago». Con [printer], el centro ya tiene esa impresora de
    /// tickets.
    Future<void> openCash(
      WidgetTester tester, {
      bool computer = false,
      TicketPrinterSetup? printer,
    }) async {
      await pumpSettings(tester, computer: computer);
      gateway.printerNow = printer;
      await tester.tap(find.text('Caja y métodos de pago'));
      await tester.pumpAndSettle();
    }

    // La fila de ese método es la más cercana al texto; la de la pantalla queda fuera.
    Finder switchFinder(String method) => find.descendant(
      of: find
          .ancestor(of: find.text(method), matching: find.byType(Row))
          .first,
      matching: find.byType(Switch),
    );

    Switch switchOf(WidgetTester tester, String method) =>
        tester.widget<Switch>(switchFinder(method));

    // En «Datos del negocio» hay dos formularios con su botón: el primero es el del negocio.
    final saveButton = find.widgetWithText(FilledButton, 'Guardar').first;

    bool canSave(WidgetTester tester) =>
        tester.widget<FilledButton>(saveButton).onPressed != null;

    Future<void> save(WidgetTester tester) async {
      // Mientras la lista se mueve no atiende toques: se espera a que pare, se trae el
      // botón a la vista y se pinta.
      await tester.pumpAndSettle();
      await tester.ensureVisible(saveButton);
      await tester.pump();
      await tester.tap(saveButton);
      await tester.pumpAndSettle();
    }

    Future<void> openTeam(
      WidgetTester tester, {
      bool clinicalRecord = true,
    }) async {
      await pumpSettings(tester, clinicalRecord: clinicalRecord);
      await tester.tap(find.text('Equipo'));
      await tester.pumpAndSettle();
    }

    /// Toca algo que puede estar fuera de la vista: espera a que la lista pare, lo trae y
    /// lo pinta antes de tocar.
    Future<void> reach(WidgetTester tester, Finder target) async {
      await tester.pumpAndSettle();
      await tester.ensureVisible(target);
      await tester.pump();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    Future<void> openSchedule(WidgetTester tester) async {
      await pumpSettings(tester);
      await tester.tap(find.text('Horario'));
      await tester.pumpAndSettle();
    }

    // La fila de ese día es la más cercana a su nombre.
    Finder inDay(String day, Finder what) => find.descendant(
      of: find.ancestor(of: find.text(day), matching: find.byType(Row)).first,
      matching: what,
    );

    Future<void> pick(WidgetTester tester, Finder button, int minute) async {
      pickedTime = minute;
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    testWidgets('la semana llega como está: cada día con sus horas o cerrado', (
      tester,
    ) async {
      await openSchedule(tester);

      expect(inDay('Lunes', find.text('09:00')), findsOneWidget);
      expect(inDay('Lunes', find.text('20:00')), findsOneWidget);
      expect(inDay('Sábado', find.text('14:00')), findsOneWidget);
      expect(inDay('Domingo', find.text('Cerrado')), findsOneWidget);
      expect(canSave(tester), isFalse);
    });

    testWidgets(
      'una hora se cambia al tocarla, y la agenda se entera al guardar',
      (tester) async {
        await openSchedule(tester);

        await pick(tester, inDay('Sábado', find.text('14:00')), 18 * 60);
        expect(inDay('Sábado', find.text('18:00')), findsOneWidget);
        await save(tester);

        expect(schedule.weekNow.slotsOf(6), const [
          OpeningSlot(opens: 9 * 60, closes: 18 * 60),
        ]);
        expect(find.text('Guardado'), findsOneWidget);
        expect(scheduleChanged, 1);
      },
    );

    testWidgets('un día se abre con el horario de los demás, y se cierra', (
      tester,
    ) async {
      await openSchedule(tester);

      await tester.ensureVisible(inDay('Domingo', find.byType(Switch)));
      await tester.tap(inDay('Domingo', find.byType(Switch)));
      await tester.pump();
      // Abre como el primer día que ya abría: no hay que escribirlo otra vez.
      expect(inDay('Domingo', find.text('09:00')), findsOneWidget);
      expect(inDay('Domingo', find.text('20:00')), findsOneWidget);

      await tester.ensureVisible(inDay('Sábado', find.byType(Switch)));
      await tester.tap(inDay('Sábado', find.byType(Switch)));
      await tester.pump();
      await save(tester);

      expect(schedule.weekNow.opensOn(7), isTrue);
      expect(schedule.weekNow.opensOn(6), isFalse);
    });

    testWidgets('un horario partido son dos tramos, que no pueden pisarse', (
      tester,
    ) async {
      await openSchedule(tester);
      // El miércoles cierra a mediodía y se le añade la tarde.
      await pick(tester, inDay('Miércoles', find.text('20:00')), 13 * 60);
      await tester.tap(inDay('Miércoles', find.text('Añadir tramo')));
      await tester.pump();
      expect(inDay('Miércoles', find.text('15:00')), findsOneWidget);
      expect(inDay('Miércoles', find.text('19:00')), findsOneWidget);
      expect(canSave(tester), isTrue);

      // Si la tarde empieza antes de que acabe la mañana, se dice y no se guarda.
      await pick(tester, inDay('Miércoles', find.text('15:00')), 12 * 60);
      expect(
        find.text(
          'Cada tramo cierra después de abrir, y dos tramos no pueden pisarse.',
        ),
        findsOneWidget,
      );
      expect(canSave(tester), isFalse);

      // Se quita el tramo que sobra y vuelve a valer.
      await tester.tap(
        inDay('Miércoles', find.byTooltip('Quitar el tramo')).last,
      );
      await tester.pump();
      expect(canSave(tester), isTrue);
    });

    testWidgets('se pone un día y se copia a los demás que abren', (
      tester,
    ) async {
      await openSchedule(tester);
      await pick(tester, inDay('Lunes', find.text('09:00')), 10 * 60);

      await tester.ensureVisible(
        find.text('Copiar el lunes a los demás días abiertos'),
      );
      await tester.tap(find.text('Copiar el lunes a los demás días abiertos'));
      await tester.pump();
      await save(tester);

      const monday = [OpeningSlot(opens: 10 * 60, closes: 20 * 60)];
      expect(schedule.weekNow.slotsOf(3), monday);
      expect(schedule.weekNow.slotsOf(6), monday);
      // El domingo estaba cerrado, y sigue cerrado.
      expect(schedule.weekNow.opensOn(7), isFalse);
    });

    testWidgets(
      'si el horario deja citas fuera, lo dice: no se cancelan solas',
      (tester) async {
        await openSchedule(tester);
        schedule.affected = 3;
        await pick(tester, inDay('Sábado', find.text('14:00')), 12 * 60);

        await save(tester);

        expect(
          find.textContaining(
            '3 citas de las próximas dos semanas quedan fuera del horario.',
          ),
          findsOneWidget,
        );
      },
    );

    Future<void> tapText(WidgetTester tester, String text) async {
      await tester.ensureVisible(find.text(text));
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
    }

    Future<void> pickDay(
      WidgetTester tester,
      String button,
      DateTime day,
    ) async {
      pickedDate = day;
      await tester.ensureVisible(find.widgetWithText(OutlinedButton, button));
      await tester.tap(find.widgetWithText(OutlinedButton, button));
      await tester.pumpAndSettle();
    }

    testWidgets(
      'los días distintos por delante salen por fecha, con lo que pasa',
      (tester) async {
        await openSchedule(tester);

        final eve = dayLabel('es', DateTime(2026, 12, 24));
        expect(find.text(eve), findsOneWidget);
        expect(inDay(eve, find.text('Abre 09:00 – 14:00')), findsOneWidget);
        expect(inDay(eve, find.text('Nochebuena')), findsOneWidget);
        final holidays = rangeLabel(
          'es',
          DateTime(2027, 2, 1),
          DateTime(2027, 2, 15),
        );
        expect(inDay(holidays, find.text('Cerrado')), findsOneWidget);
        // Lo que ya pasó no se enseña.
        expect(find.text('Inventario de octubre'), findsNothing);
      },
    );

    testWidgets(
      'se cierra unos días, y se avisa de las citas que quedan fuera',
      (tester) async {
        await openSchedule(tester);
        schedule.affected = 2;
        await tapText(tester, 'Añadir un día distinto');

        await pickDay(tester, 'Desde', DateTime(2026, 12, 28));
        // El final no puede quedar antes del principio: se lleva con él.
        expect(
          find.text(dayLabel('es', DateTime(2026, 12, 28))),
          findsNWidgets(2),
        );
        await pickDay(tester, 'Hasta', DateTime(2026, 12, 31));
        await tester.enterText(
          find.widgetWithText(TextField, 'Motivo (opcional)'),
          'Obras',
        );
        await tapText(tester, 'Añadir');

        final added = schedule.distinct.last;
        expect(added.closed, isTrue);
        expect(added.from, DateTime(2026, 12, 28));
        expect(added.to, DateTime(2026, 12, 31));
        expect(added.reason, 'Obras');
        expect(find.text('Obras'), findsOneWidget);
        // Se miran los días del cierre, no las dos semanas que vienen.
        expect(schedule.reviewed, (
          DateTime(2026, 12, 28),
          DateTime(2026, 12, 31),
        ));
        expect(
          find.textContaining('2 citas ya reservadas de esos días'),
          findsOneWidget,
        );
        expect(scheduleChanged, 1);
      },
    );

    testWidgets(
      'un día abre con otro horario: sus tramos se eligen como los de la semana',
      (tester) async {
        await openSchedule(tester);
        await tapText(tester, 'Añadir un día distinto');
        await tapText(tester, 'Abre con otro horario');

        await pickDay(tester, 'Día', DateTime(2026, 12, 20));
        // Un horario propio es de un solo día: no hay «hasta».
        expect(find.widgetWithText(OutlinedButton, 'Hasta'), findsNothing);
        await pick(tester, find.text('14:00').last, 18 * 60);
        await tapText(tester, 'Añadir');

        final added = schedule.distinct.last;
        expect(added.closed, isFalse);
        expect(added.from, DateTime(2026, 12, 20));
        expect(added.slots, const [
          OpeningSlot(opens: 9 * 60, closes: 18 * 60),
        ]);
        expect(
          inDay(
            dayLabel('es', DateTime(2026, 12, 20)),
            find.text('Abre 09:00 – 18:00'),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('un día distinto se quita, y vuelve a seguir la semana', (
      tester,
    ) async {
      await openSchedule(tester);
      final eve = dayLabel('es', DateTime(2026, 12, 24));

      await tester.ensureVisible(inDay(eve, find.text('Quitar')));
      await tester.tap(inDay(eve, find.text('Quitar')));
      await tester.pumpAndSettle();

      expect(find.text(eve), findsNothing);
      expect(schedule.distinct.any((day) => !day.closed), isFalse);
    });

    testWidgets('un feriado se abre con el horario de su día de la semana', (
      tester,
    ) async {
      await openSchedule(tester);
      // Por defecto, un feriado es día cerrado.
      expect(
        inDay('Inmaculada Concepción', find.text('Cerrado')),
        findsOneWidget,
      );

      await tester.ensureVisible(
        inDay('Inmaculada Concepción', find.byType(Switch)),
      );
      await tester.tap(inDay('Inmaculada Concepción', find.byType(Switch)));
      await tester.pumpAndSettle();

      expect(schedule.openHolidays, {'inmaculada'});
      // El 8 de diciembre de 2026 cae en martes.
      expect(
        inDay('Inmaculada Concepción', find.text('Abre como un martes')),
        findsOneWidget,
      );
      // El que ya pasó no se puede decidir.
      expect(
        tester
            .widget<Switch>(inDay('Todos los Santos', find.byType(Switch)))
            .onChanged,
        isNull,
      );
    });

    testWidgets(
      'si un cierre cae en un feriado, manda el cierre y no hay nada que decidir',
      (tester) async {
        await pumpSettings(tester);
        schedule.distinct.add(
          DistinctDay.closure(
            id: 'navidades',
            from: DateTime(2026, 12, 24),
            to: DateTime(2026, 12, 26),
            reason: 'Navidades',
          ),
        );
        await tester.tap(find.text('Horario'));
        await tester.pumpAndSettle();

        expect(
          inDay('Navidad', find.text('Cerrado por un cierre')),
          findsOneWidget,
        );
        expect(inDay('Navidad', find.byType(Switch)), findsNothing);
        // Y el horario propio de Nochebuena queda tapado por ese cierre: se dice.
        expect(
          find.text('Ese día hay un cierre, y manda el cierre.'),
          findsOneWidget,
        );
      },
    );

    testWidgets('los feriados del año que viene se miran con su pestaña', (
      tester,
    ) async {
      await openSchedule(tester);
      expect(find.text('Año Nuevo'), findsNothing);

      await tapText(tester, '2027');

      expect(find.text('Año Nuevo'), findsOneWidget);
      expect(find.text('Navidad'), findsNothing);
    });

    Future<void> openBusiness(WidgetTester tester) async {
      await pumpSettings(tester);
      await tester.tap(find.text('Datos del negocio'));
      await tester.pumpAndSettle();
    }

    testWidgets('los datos del negocio llegan como están y se guardan', (
      tester,
    ) async {
      await openBusiness(tester);
      // El documento se llama como en el país del centro.
      expect(find.widgetWithText(TextField, 'RUC'), findsOneWidget);
      expect(find.text('20601234567'), findsOneWidget);
      expect(canSave(tester), isFalse);

      await tester.enterText(
        find.widgetWithText(TextField, 'Nombre comercial'),
        '  Lumière Miraflores ',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Razón social'),
        '',
      );
      await tester.ensureVisible(find.text('Régimen MYPE Tributario'));
      await tester.tap(find.text('Régimen MYPE Tributario'));
      await tester.ensureVisible(find.text('Peluquería y barbería'));
      await tester.tap(find.text('Peluquería y barbería'));
      await tester.pump();
      await save(tester);

      expect(
        business.dataNow,
        const BusinessData(
          tradeName: 'Lumière Miraflores',
          legalName: null,
          taxId: '20601234567',
          taxRegimeCode: 'RMT',
          // Estética ya lo era; ahora además hace peluquería.
          centerTypes: {'AESTHETIC', 'HAIR'},
          clientTerm: 'CLIENTA',
        ),
      );
      expect(find.text('Guardado'), findsOneWidget);
      // El nombre del centro se enseña en más sitios: se avisa.
      expect(businessChanged, 1);
    });

    testWidgets(
      'a qué se dedica se marca y se desmarca: puede ser varias cosas',
      (tester) async {
        await openBusiness(tester);
        // Llega con lo que ya tiene; marcarlo y desmarcarlo lo deja como estaba.
        await tester.ensureVisible(find.text('Peluquería y barbería'));
        await tester.tap(find.text('Peluquería y barbería'));
        await tester.pump();
        expect(canSave(tester), isTrue);
        await tester.tap(find.text('Peluquería y barbería'));
        await tester.pump();
        expect(canSave(tester), isFalse);

        // Deja la estética y pasa a ser solo peluquería.
        await tester.tap(find.text('Estética'));
        await tester.tap(find.text('Peluquería y barbería'));
        await tester.pump();
        await save(tester);

        expect(business.dataNow.centerTypes, {'HAIR'});
      },
    );

    testWidgets('elige cómo llama a quien atiende, y la app se entera', (
      tester,
    ) async {
      await openBusiness(tester);

      await tester.ensureVisible(find.text('Pacientes'));
      await tester.tap(find.text('Pacientes'));
      await tester.pump();
      await save(tester);

      expect(business.dataNow.clientTerm, 'PACIENTE');
      // Con esa palabra habla desde ahora toda la app: se avisa para que la vuelva a leer.
      expect(businessChanged, 1);
    });

    testWidgets(
      'el contacto de la sede se guarda aparte, con el WhatsApp sin espacios',
      (tester) async {
        await openBusiness(tester);
        expect(find.text('Av. Larco 345, Miraflores'), findsOneWidget);
        expect(find.text('(01) 444 5566'), findsOneWidget);
        // Los dos formularios tienen su botón: el del contacto es el segundo.
        final saveContact = find.widgetWithText(FilledButton, 'Guardar').last;
        expect(tester.widget<FilledButton>(saveContact).onPressed, isNull);

        // Sin el prefijo del país no vale, y se dice.
        await tester.enterText(
          find.widgetWithText(TextField, 'WhatsApp'),
          '987 654 321',
        );
        await tester.pump();
        expect(
          find.text('Le falta el prefijo del país, con su +.'),
          findsOneWidget,
        );
        expect(tester.widget<FilledButton>(saveContact).onPressed, isNull);

        await tester.enterText(
          find.widgetWithText(TextField, 'WhatsApp'),
          '+51 987 654 321',
        );
        await tester.pump();
        await tester.pumpAndSettle();
        await tester.ensureVisible(saveContact);
        await tester.pump();
        await tester.tap(saveContact);
        await tester.pumpAndSettle();

        expect(
          business.contactNow,
          const BranchContact(
            address: 'Av. Larco 345, Miraflores',
            phone: '(01) 444 5566',
            whatsapp: '+51987654321',
          ),
        );
        // Se enseña como ha quedado guardado.
        expect(find.text('+51987654321'), findsOneWidget);
        // Los datos del negocio no se han tocado.
        expect(businessChanged, 0);
      },
    );

    testWidgets('sin nombre comercial no se guarda', (tester) async {
      await openBusiness(tester);

      await tester.enterText(
        find.widgetWithText(TextField, 'Nombre comercial'),
        '   ',
      );
      await tester.pump();

      expect(find.text('Hace falta un nombre'), findsOneWidget);
      expect(canSave(tester), isFalse);
    });

    testWidgets('si el documento no vale o ya está cogido, lo dice', (
      tester,
    ) async {
      await openBusiness(tester);
      await tester.enterText(find.widgetWithText(TextField, 'RUC'), '123');
      await tester.pump();
      business.failure = const SettingsFailure(
        SettingsFailureReason.taxIdInvalid,
      );
      await save(tester);
      expect(
        find.text('Revisa el número: no tiene el formato de un RUC.'),
        findsOneWidget,
      );
      expect(businessChanged, 0);

      business.failure = const SettingsFailure(
        SettingsFailureReason.taxIdTaken,
      );
      await save(tester);
      expect(
        find.text('Ese RUC ya lo tiene registrado otro centro.'),
        findsOneWidget,
      );
      expect(business.dataNow.taxId, '20601234567');
    });

    testWidgets('quien no es administradora solo tiene su cuenta', (
      tester,
    ) async {
      await pumpSettings(tester, admin: false);

      expect(find.text('Lo de mi cuenta'), findsOneWidget);
      expect(find.text('Caja y métodos de pago'), findsNothing);
    });

    testWidgets('una administradora empieza por su cuenta y elige apartado', (
      tester,
    ) async {
      await pumpSettings(tester);
      expect(find.text('Ajustes'), findsOneWidget);
      expect(find.text('Lo de mi cuenta'), findsOneWidget);

      await tester.tap(find.text('Caja y métodos de pago'));
      await tester.pumpAndSettle();

      expect(find.text('Lo de mi cuenta'), findsNothing);
      expect(find.text('CON QUÉ SE PUEDE PAGAR'), findsOneWidget);
      expect(switchOf(tester, 'Efectivo').value, isTrue);
      expect(switchOf(tester, 'Plin').value, isFalse);
    });

    testWidgets('un método de pago se enciende al momento', (tester) async {
      await openCash(tester);

      await tester.tap(switchFinder('Plin'));
      await tester.pumpAndSettle();

      expect(gateway.enabled, contains('plin'));
      expect(switchOf(tester, 'Plin').value, isTrue);
      // La caja, que los tenía leídos, se entera.
      expect(methodsChanged, 1);
    });

    testWidgets('el único método que queda no se puede apagar', (tester) async {
      await pumpSettings(tester);
      gateway.enabled.remove('yape');
      await tester.tap(find.text('Caja y métodos de pago'));
      await tester.pumpAndSettle();

      expect(switchOf(tester, 'Efectivo').onChanged, isNull);
      expect(switchOf(tester, 'Plin').onChanged, isNotNull);
      expect(
        find.text(
          'Tiene que quedar al menos uno: el centro ha de poder cobrar.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('los métodos se ponen en el orden en que la caja los ofrece', (
      tester,
    ) async {
      await openCash(tester);
      expect(find.text('La caja los ofrece en este orden.'), findsOneWidget);
      // El primero no sube más y el último no baja más.
      expect(
        tester
            .widget<IconButton>(
              find.widgetWithIcon(IconButton, Icons.arrow_upward).first,
            )
            .onPressed,
        isNull,
      );
      expect(
        tester
            .widget<IconButton>(
              find.widgetWithIcon(IconButton, Icons.arrow_downward).last,
            )
            .onPressed,
        isNull,
      );

      await tester.tap(find.byTooltip('Subir Yape'));
      await tester.pumpAndSettle();
      expect(gateway.order, ['yape', 'efectivo', 'plin']);
      expect(
        tester.getTopLeft(find.text('Yape')).dy,
        lessThan(tester.getTopLeft(find.text('Efectivo')).dy),
      );
      // La caja abierta al lado se entera.
      expect(methodsChanged, 1);

      await tester.tap(find.byTooltip('Bajar Yape'));
      await tester.pumpAndSettle();
      expect(gateway.order, ['efectivo', 'yape', 'plin']);
    });

    testWidgets('si apagar un método no sale, lo dice y sigue encendido', (
      tester,
    ) async {
      await openCash(tester);
      gateway.failure = const SettingsFailure(
        SettingsFailureReason.unreachable,
      );

      await tester.tap(switchFinder('Yape'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('No hay conexión con el servidor'),
        findsOneWidget,
      );
      expect(switchOf(tester, 'Yape').value, isTrue);
      expect(methodsChanged, 0);
    });

    testWidgets('cada método dice su comisión, menos el efectivo, y se cambia '
        'ahí mismo', (tester) async {
      await pumpSettings(tester);
      gateway.fees['plin'] = const MethodFee(percent: 2.5);
      await tester.tap(find.text('Caja y métodos de pago'));
      await tester.pumpAndSettle();

      // El efectivo ni la tiene ni la ofrece.
      expect(find.text('Sin comisión'), findsOneWidget);
      expect(find.text('Comisión 2,5 %'), findsOneWidget);
      expect(find.text('Cambiar'), findsNWidgets(2));

      // La de Yape, que no tiene: se abren sus dos campos, vacíos.
      await tester.tap(find.text('Cambiar').first);
      await tester.pumpAndSettle();
      expect(find.text('Cambiar'), findsOneWidget);
      final feeSave = find.widgetWithText(FilledButton, 'Guardar').first;
      bool canSaveFee() =>
          tester.widget<FilledButton>(feeSave).onPressed != null;
      expect(canSaveFee(), isFalse);
      expect(
        find.text('Sin comisión: te llega todo lo que cobras.'),
        findsOneWidget,
      );

      // El ejemplo se calcula mientras se escribe.
      await tester.enterText(
        find.widgetWithText(TextField, 'Porcentaje'),
        '3.99',
      );
      await tester.pump();
      expect(
        find.text('De un cobro de S/ 100.00 te llegan S/ 96.01.'),
        findsOneWidget,
      );
      expect(canSaveFee(), isTrue);

      // Fuera de rango no se guarda, y lo dice.
      await tester.enterText(
        find.widgetWithText(TextField, 'Porcentaje'),
        '31',
      );
      await tester.pump();
      expect(find.text('De 0 a 30'), findsOneWidget);
      expect(canSaveFee(), isFalse);

      await tester.enterText(
        find.widgetWithText(TextField, 'Porcentaje'),
        '3,99',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Fijo por cobro (opcional)'),
        '0.30',
      );
      await tester.pump();
      expect(
        find.text('De un cobro de S/ 100.00 te llegan S/ 95.71.'),
        findsOneWidget,
      );
      await tester.tap(feeSave);
      await tester.pumpAndSettle();

      expect(gateway.fees['yape'], const MethodFee(percent: 3.99, fixed: 0.3));
      expect(find.text('Comisión 3,99 % + S/ 0.30 por cobro'), findsOneWidget);
      // Guardada, los campos se cierran.
      expect(find.widgetWithText(TextField, 'Porcentaje'), findsNothing);
      expect(find.text('Cambiar'), findsNWidgets(2));

      // «Cancelar» no cambia nada; y se quita dejando los campos vacíos.
      await tester.tap(find.text('Cambiar').last);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextField>(find.widgetWithText(TextField, 'Porcentaje'))
            .controller!
            .text,
        '2,5',
      );
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(gateway.fees['plin'], const MethodFee(percent: 2.5));
      await tester.tap(find.text('Cambiar').last);
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, 'Porcentaje'), '');
      await tester.pump();
      await tester.tap(feeSave);
      await tester.pumpAndSettle();
      expect(gateway.fees['plin'], MethodFee.none);
      expect(find.text('Sin comisión'), findsOneWidget);
    });

    testWidgets('si la comisión no se guarda, lo dice y los campos siguen '
        'abiertos', (tester) async {
      await openCash(tester);
      await tester.tap(find.text('Cambiar').first);
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, 'Porcentaje'), '4');
      await tester.pump();
      gateway.failure = const SettingsFailure(
        SettingsFailureReason.unreachable,
      );

      await tester.tap(find.widgetWithText(FilledButton, 'Guardar').first);
      await tester.pumpAndSettle();

      expect(
        find.textContaining('No hay conexión con el servidor'),
        findsOneWidget,
      );
      expect(find.widgetWithText(TextField, 'Porcentaje'), findsOneWidget);
      expect(gateway.fees, isEmpty);
    });

    testWidgets('las reglas se guardan con su botón, cuando algo cambia', (
      tester,
    ) async {
      await openCash(tester);
      // Llegan como están: nada que guardar.
      expect(find.text('10'), findsOneWidget);
      expect(canSave(tester), isFalse);

      await tester.enterText(find.widgetWithText(TextField, 'Hasta'), '12,5');
      await tester.tap(find.text('Pasa a saldo a favor'));
      await tester.tap(find.text('Caduca'));
      await tester.pump();
      // Falta decir a los cuántos meses.
      expect(find.text('De 1 a 120'), findsOneWidget);
      expect(canSave(tester), isFalse);
      await tester.enterText(find.widgetWithText(TextField, 'Meses'), '12');
      await tester.pump();

      // El primer «Guardar» del apartado es el de las reglas; el otro, el de la impresora.
      await tester.ensureVisible(saveButton);
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      expect(
        gateway.rulesNow,
        const CashRules(
          discountLimitPercent: 12.5,
          lateDeposit: LateDepositPolicy.credit,
          creditExpiryMonths: 12,
        ),
      );
      expect(find.text('Guardado'), findsOneWidget);
      // Ya está guardado: hasta que no cambie otra cosa, nada que guardar.
      expect(canSave(tester), isFalse);
    });

    testWidgets('un descuento de más de 100 no se puede guardar', (
      tester,
    ) async {
      await openCash(tester);

      await tester.enterText(find.widgetWithText(TextField, 'Hasta'), '150');
      await tester.pump();

      expect(find.text('De 0 a 100'), findsOneWidget);
      expect(canSave(tester), isFalse);
    });

    testWidgets('si guardar no sale, lo dice y se puede reintentar', (
      tester,
    ) async {
      await openCash(tester);
      await tester.enterText(find.widgetWithText(TextField, 'Hasta'), '20');
      await tester.pump();
      gateway.failure = const SettingsFailure(
        SettingsFailureReason.centerSuspended,
      );

      await tester.ensureVisible(saveButton);
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      expect(
        find.text('El centro está suspendido: no se pueden hacer cambios.'),
        findsOneWidget,
      );
      expect(gateway.saves, 0);
      expect(canSave(tester), isTrue);
    });

    testWidgets('si las reglas no cargan, se puede reintentar', (tester) async {
      await pumpSettings(tester);
      gateway.rulesUnreachable = true;
      await tester.tap(find.text('Caja y métodos de pago'));
      await tester.pumpAndSettle();
      expect(find.text('No se ha podido cargar.'), findsOneWidget);

      gateway.rulesUnreachable = false;
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();

      expect(find.text('No se ha podido cargar.'), findsNothing);
      expect(find.widgetWithText(TextField, 'Hasta'), findsOneWidget);
    });

    // El «Guardar» de la impresora de tickets, que va debajo del de las reglas.
    final savePrinter = find.widgetWithText(FilledButton, 'Guardar').last;
    final printSample = find.widgetWithText(
      OutlinedButton,
      'Imprimir una prueba',
    );

    bool canSavePrinter(WidgetTester tester) =>
        tester.widget<FilledButton>(savePrinter).onPressed != null;

    bool canPrintSample(WidgetTester tester) =>
        tester.widget<OutlinedButton>(printSample).onPressed != null;

    testWidgets(
      'la impresora de tickets se pone con su rollo y su dirección, y se prueba antes de guardar',
      (tester) async {
        await openCash(tester);
        // El centro nace sin impresora: no hay nada más que decir de ella.
        expect(find.text('IMPRESORA DE TICKETS'), findsOneWidget);
        expect(find.widgetWithText(TextField, 'Dirección IP'), findsNothing);
        expect(printSample, findsNothing);
        expect(canSavePrinter(tester), isFalse);

        await reach(tester, find.text('Rollo de 80 mm'));
        expect(canSavePrinter(tester), isTrue);
        // Sin su dirección, una tablet no llega a ella: no hay prueba que hacer.
        expect(canPrintSample(tester), isFalse);

        // Solo la dirección: con el puerto, o con otra cosa, no vale.
        final host = find.widgetWithText(TextField, 'Dirección IP');
        await tester.enterText(host, '192.168.1.50:9100');
        await tester.pump();
        expect(find.text('Ejemplo: 192.168.1.50'), findsOneWidget);
        expect(canSavePrinter(tester), isFalse);
        expect(canPrintSample(tester), isFalse);

        await tester.enterText(host, ' 192.168.1.50 ');
        await tester.pump();
        expect(find.text('Ejemplo: 192.168.1.50'), findsNothing);
        await reach(tester, switchFinder('Imprimir al cobrar'));

        // La prueba sale con lo escrito, sin haberlo guardado.
        await reach(tester, printSample);
        expect(gateway.samplesAsked, [PrinterRoll.mm80]);
        expect(printing.printed.single, (bytes: 5, host: '192.168.1.50'));
        expect(gateway.printerSaves, 0);

        await reach(tester, savePrinter);
        expect(
          gateway.printerNow,
          const TicketPrinterSetup(
            roll: PrinterRoll.mm80,
            host: '192.168.1.50',
            printOnCharge: true,
          ),
        );
        expect(find.text('Guardado'), findsOneWidget);
        expect(canSavePrinter(tester), isFalse);
      },
    );

    testWidgets('si la prueba no sale, lo dice', (tester) async {
      await openCash(
        tester,
        printer: const TicketPrinterSetup(
          roll: PrinterRoll.mm58,
          host: '192.168.1.50',
          printOnCharge: false,
        ),
      );
      // Llega como está guardada: nada que guardar.
      expect(find.text('192.168.1.50'), findsOneWidget);
      expect(canSavePrinter(tester), isFalse);

      printing.off = true;
      await reach(tester, printSample);
      expect(gateway.samplesAsked, [PrinterRoll.mm58]);
      expect(
        find.text(
          'La prueba no ha salido. Comprueba que la impresora está encendida '
          'y conectada, y que esa es su dirección.',
        ),
        findsOneWidget,
      );

      // Al cambiar algo, el aviso se va; y si lo que falla es el servidor, se dice eso.
      await tester.enterText(
        find.widgetWithText(TextField, 'Dirección IP'),
        '192.168.1.51',
      );
      await tester.pump();
      expect(find.textContaining('La prueba no ha salido'), findsNothing);
      gateway.failure = const SettingsFailure(
        SettingsFailureReason.unreachable,
      );
      await reach(tester, printSample);
      expect(
        find.textContaining('No hay conexión con el servidor'),
        findsOneWidget,
      );
      expect(printing.printed, isEmpty);
    });

    testWidgets('la impresora de tickets se quita', (tester) async {
      await openCash(
        tester,
        printer: const TicketPrinterSetup(
          roll: PrinterRoll.mm80,
          host: '192.168.1.50',
          printOnCharge: true,
        ),
      );

      await reach(tester, find.text('Sin impresora'));
      expect(find.widgetWithText(TextField, 'Dirección IP'), findsNothing);
      expect(printSample, findsNothing);
      await reach(tester, savePrinter);

      expect(gateway.printerSaves, 1);
      expect(gateway.printerNow, isNull);
      expect(canSavePrinter(tester), isFalse);
    });

    testWidgets(
      'desde un ordenador se prueba sin dirección: imprime con la que tiene instalada',
      (tester) async {
        await openCash(
          tester,
          computer: true,
          printer: const TicketPrinterSetup(
            roll: PrinterRoll.mm58,
            host: null,
            printOnCharge: false,
          ),
        );

        await reach(tester, printSample);

        expect(gateway.samplesAsked, [PrinterRoll.mm58]);
        expect(printing.printed.single, (bytes: 5, host: null));
      },
    );

    testWidgets('si guardar la impresora no sale, lo dice', (tester) async {
      await openCash(tester);
      await reach(tester, find.text('Rollo de 58 mm'));
      gateway.failure = const SettingsFailure(
        SettingsFailureReason.centerSuspended,
      );

      await reach(tester, savePrinter);

      expect(
        find.text('El centro está suspendido: no se pueden hacer cambios.'),
        findsOneWidget,
      );
      expect(gateway.printerNow, isNull);
      expect(canSavePrinter(tester), isTrue);
    });

    testWidgets(
      'el equipo sale con lo que hace cada cual y quién no tiene PIN',
      (tester) async {
        await openTeam(tester);
        // En la lista y, debajo, en el cuadrante.
        expect(find.text('Camila Torres'), findsNWidgets(2));
        expect(find.text('Atiende (Senior)'), findsOneWidget);
        expect(find.text('Recepción y caja'), findsOneWidget);
        expect(find.text('Atiende · Administra'), findsOneWidget);
        // Solo Rosa está sin PIN.
        expect(find.text('Sin PIN'), findsOneWidget);
        // Quien ya no trabaja aquí no sale hasta que se pide.
        expect(find.text('Zoe Antigua'), findsNothing);

        await reach(
          tester,
          find.text('Ver también a quien ya no trabaja aquí (1)'),
        );
        expect(find.text('Zoe Antigua'), findsOneWidget);
        expect(find.text('Ya no trabaja aquí'), findsOneWidget);
      },
    );

    testWidgets(
      'dar de alta a alguien que atiende: nace viendo la ficha clínica, y se le pone PIN',
      (tester) async {
        await openTeam(tester);
        await reach(tester, find.text('Añadir a alguien'));
        expect(find.text('NUEVA PERSONA'), findsOneWidget);
        expect(canSave(tester), isFalse);
        // Lo de profesional no sale hasta que se dice que atiende, y el PIN, hasta que existe.
        expect(find.text('Como profesional'), findsNothing);
        expect(find.text('PIN'), findsNothing);

        await tester.enterText(
          find.widgetWithText(TextField, 'Nombre y apellidos'),
          ' Lucía Paredes ',
        );
        await tester.pump();
        // Con nombre y sin decir qué hace, todavía no vale.
        expect(
          find.text('Tiene que atender o llevar algo del centro.'),
          findsOneWidget,
        );
        expect(canSave(tester), isFalse);

        await reach(tester, attendsSwitch());
        expect(find.text('Como profesional'), findsOneWidget);
        await reach(tester, find.text('Junior'));
        await save(tester);

        final lucia = team.named('Lucía Paredes');
        expect(
          lucia.data,
          const TeamMemberData(
            fullName: 'Lucía Paredes',
            roles: {TeamRole.professional},
            levelId: 'l1',
            clinicalPermission: true,
            schedulingPermission: false,
            chargingPermission: false,
            active: true,
          ),
        );
        expect(teamChanged, 1);
        expect(find.text('Guardado'), findsOneWidget);
        // Ya existe: ahora se le puede poner el PIN, y se avisa de que no tiene.
        expect(find.text('LUCÍA PAREDES'), findsOneWidget);
        expect(find.text('Sin PIN'), findsOneWidget);
        expect(find.text('No puede entrar en la tablet.'), findsOneWidget);
        final savePin = find.widgetWithText(OutlinedButton, 'Guardar PIN');
        expect(tester.widget<OutlinedButton>(savePin).onPressed, isNull);

        await tester.enterText(
          find.widgetWithText(TextField, 'PIN nuevo'),
          '4821',
        );
        await tester.pump();
        await reach(tester, savePin);

        expect(team.pins[lucia.id], '4821');
        expect(find.text('Tiene PIN'), findsOneWidget);
        expect(find.text('PIN guardado.'), findsOneWidget);
      },
    );

    testWidgets('quien administra necesita un correo, y que valga', (
      tester,
    ) async {
      await openTeam(tester);
      await reach(tester, find.text('Rosa Mendoza'));
      expect(find.text('ROSA MENDOZA'), findsOneWidget);
      expect(canSave(tester), isFalse);

      // Lleva la recepción; administrar la incluye, así que es una cosa o la otra.
      expect(
        find.text(
          'La agenda de todo el equipo, Preparar, las fichas y la caja.',
        ),
        findsOneWidget,
      );
      await reach(tester, find.text('Administra'));
      expect(
        find.text(
          'Todo lo de recepción y caja y, además, la configuración del centro, '
          'anular y devolver, y aprobar descuentos.',
        ),
        findsOneWidget,
      );
      expect(find.text('Quien administra necesita un correo.'), findsOneWidget);
      expect(canSave(tester), isFalse);

      await tester.enterText(find.widgetWithText(TextField, 'Correo'), 'rosa');
      await tester.pump();
      expect(find.text('Ese correo no parece válido.'), findsOneWidget);
      expect(canSave(tester), isFalse);

      await tester.enterText(
        find.widgetWithText(TextField, 'Correo'),
        'Rosa@Lumiere.test',
      );
      await tester.pump();
      expect(
        find.text('Con él entra a administrar: ahí le llega la invitación.'),
        findsOneWidget,
      );

      // Ese correo ya administra otro centro: se dice y no se pierde lo escrito.
      team.failure = const SettingsFailure(SettingsFailureReason.emailTaken);
      await save(tester);
      expect(
        find.text(
          'Ese correo ya lo usa otra persona para administrar un centro.',
        ),
        findsOneWidget,
      );

      await save(tester);
      final rosa = team.named('Rosa Mendoza').data;
      expect(rosa.roles, {TeamRole.admin});
      expect(rosa.email, 'rosa@lumiere.test');
    });

    testWidgets(
      'un centro sin ficha clínica pregunta quién ve lo firmado, no por la colegiatura',
      (tester) async {
        await openTeam(tester, clinicalRecord: false);
        await reach(tester, find.text('Camila Torres').first);

        expect(find.text('Como profesional'), findsOneWidget);
        expect(find.text('Ve la ficha clínica'), findsNothing);
        // Los consentimientos no son de la ficha: alguien tiene que poder verlos.
        expect(find.text('Ve los documentos firmados'), findsOneWidget);
        expect(find.text('Número de colegiatura (opcional)'), findsNothing);
        // Solo atiende: se le puede dejar reservar y mover citas, y cobrar las suyas. Son
        // los dos últimos interruptores, en ese orden.
        expect(find.text('Puede reservar y mover citas'), findsOneWidget);
        expect(find.text('Puede cobrar sus citas'), findsOneWidget);
        final switches = tester.widgetList(find.byType(Switch)).length;
        await reach(tester, find.byType(Switch).at(switches - 2));
        await reach(tester, find.byType(Switch).last);
        await save(tester);
        expect(team.named('Camila Torres').data.schedulingPermission, isTrue);
        expect(team.named('Camila Torres').data.chargingPermission, isTrue);

        // A quien ya lleva la recepción no hay que dárselos aparte, ni se le guardan: no
        // vuelven solos el día que deje de llevarla.
        await reach(tester, find.text('Recepción y caja'));
        expect(find.text('Puede reservar y mover citas'), findsNothing);
        expect(find.text('Puede cobrar sus citas'), findsNothing);
        await save(tester);
        expect(team.named('Camila Torres').data.schedulingPermission, isFalse);
        expect(team.named('Camila Torres').data.chargingPermission, isFalse);
      },
    );

    testWidgets(
      'que alguien ya no trabaja aquí se confirma, y si le quedan citas se dice',
      (tester) async {
        await openTeam(tester);
        await reach(tester, find.text('Camila Torres').first);
        final leave = find.widgetWithText(TextButton, 'Ya no trabaja aquí');

        await reach(tester, leave);
        expect(team.named('Camila Torres').data.active, isTrue);
        team.failure = const SettingsFailure(
          SettingsFailureReason.hasAppointments,
        );
        await reach(tester, find.text('Sí, ya no trabaja aquí'));
        expect(
          find.text(
            'Tiene citas por delante. Muévelas a otra persona o cancélalas antes.',
          ),
          findsOneWidget,
        );
        expect(team.named('Camila Torres').data.active, isTrue);

        await reach(tester, leave);
        await reach(tester, find.text('Sí, ya no trabaja aquí'));
        expect(team.named('Camila Torres').data.active, isFalse);
        // Quien no trabaja aquí no tiene PIN que poner, y se la puede volver a dar de alta.
        expect(find.text('PIN'), findsNothing);

        await reach(tester, find.text('Vuelve a trabajar aquí'));
        expect(team.named('Camila Torres').data.active, isTrue);
        expect(teamChanged, 2);
      },
    );

    testWidgets(
      'las citas de quien se va se pasan de una vez a otra persona que atiende',
      (tester) async {
        await openTeam(tester);
        team.upcoming['e1'] = 3;
        team.handoverLeft = 1;
        await reach(tester, find.text('Camila Torres').first);
        // No se habla de sus citas hasta que se dice que se va.
        expect(find.text('Tiene 3 citas por venir.'), findsNothing);
        await reach(
          tester,
          find.widgetWithText(TextButton, 'Ya no trabaja aquí'),
        );
        expect(find.text('Tiene 3 citas por venir.'), findsOneWidget);
        // Se le pueden pasar a quien atiende y sigue en el equipo: ni a recepción ni a
        // quien ya se fue.
        expect(find.widgetWithText(OptionButton, 'Rosa Mendoza'), findsNothing);
        expect(find.widgetWithText(OptionButton, 'Zoe Antigua'), findsNothing);
        final pass = find.widgetWithText(OutlinedButton, 'Pasar las citas');
        expect(tester.widget<OutlinedButton>(pass).onPressed, isNull);

        await reach(
          tester,
          find.widgetWithText(OptionButton, 'Valeria Quispe'),
        );
        await reach(tester, pass);
        expect(team.handovers, [('e1', 'e3')]);
        expect(find.text('2 citas pasadas a Valeria Quispe.'), findsOneWidget);
        // La que no ha cabido se dice, con su motivo, y sigue contando.
        expect(
          find.text(
            'Esta no ha cabido y sigue como estaba. Muévela desde la agenda:',
          ),
          findsOneWidget,
        );
        expect(find.text('El hueco ya está ocupado'), findsOneWidget);
        expect(find.text('Tiene 1 cita por venir.'), findsOneWidget);
      },
    );

    testWidgets('quien no tiene citas por venir se va sin más preguntas', (
      tester,
    ) async {
      await openTeam(tester);
      await reach(tester, find.text('Camila Torres').first);
      await reach(
        tester,
        find.widgetWithText(TextButton, 'Ya no trabaja aquí'),
      );
      expect(find.text('Pasar las citas'), findsNothing);
      expect(find.text('Sí, ya no trabaja aquí'), findsOneWidget);
    });

    testWidgets('desde otra sección se llega a lo de la propia cuenta', (
      tester,
    ) async {
      await openTeam(tester);
      expect(find.text('Lo de mi cuenta'), findsNothing);
      accountVisits.value++;
      await tester.pumpAndSettle();
      expect(find.text('Lo de mi cuenta'), findsOneWidget);
    });

    testWidgets('el cuadrante dice qué horario hace cada cual cada día', (
      tester,
    ) async {
      await openTeam(tester);
      expect(staff.rosterWeeks, [0]);
      expect(find.text('CUADRANTE'), findsOneWidget);
      // La semana del lunes 16 al domingo 22 de noviembre.
      expect(find.text('lun 16'), findsOneWidget);
      expect(find.text('dom 22'), findsOneWidget);
      // Camila trabaja partido cuatro días, y el miércoles está de vacaciones.
      expect(find.text('09:00–14:00\n16:00–20:00'), findsNWidgets(4));
      expect(find.text('Vacaciones'), findsOneWidget);
      // Salen quienes atienden y siguen en el equipo: Rosa, de recepción y sin horario,
      // no; Zoe, que ya no trabaja aquí, tampoco.
      final roster = find.byType(TeamRoster);
      Finder inRoster(String name) =>
          find.descendant(of: roster, matching: find.text(name));
      expect(inRoster('Camila Torres'), findsOneWidget);
      expect(inRoster('Valeria Quispe'), findsOneWidget);
      expect(inRoster('Rosa Mendoza'), findsNothing);
      expect(inRoster('Zoe Antigua'), findsNothing);
      // Esta semana es la de partida: no hay a dónde volver.
      final thisWeek = find.widgetWithText(TextButton, 'Esta semana');
      expect(tester.widget<TextButton>(thisWeek).onPressed, isNull);

      // La semana que viene, y vuelta a esta.
      await reach(tester, find.byTooltip('Semana siguiente'));
      expect(staff.rosterWeeks.last, 1);
      expect(find.text('lun 23'), findsOneWidget);
      expect(find.text('Vacaciones'), findsNothing);
      await reach(tester, thisWeek);
      expect(find.text('lun 16'), findsOneWidget);

      // Tocar a alguien abre su ficha, que es donde se cambia su horario.
      await reach(tester, inRoster('Camila Torres'));
      expect(find.text('SU HORARIO'), findsOneWidget);
    });

    testWidgets('los niveles se ordenan con sus flechas', (tester) async {
      await openTeam(tester);
      IconButton arrow(String tooltip) => tester.widget<IconButton>(
        find.ancestor(
          of: find.byTooltip(tooltip),
          matching: find.byType(IconButton),
        ),
      );

      // El primero no sube y el último no baja.
      expect(arrow('Subir Junior').onPressed, isNull);
      expect(arrow('Bajar Senior').onPressed, isNull);

      await reach(tester, find.byTooltip('Bajar Junior'));
      expect(team.levels.map((level) => level.name), ['Senior', 'Junior']);
      expect(arrow('Subir Senior').onPressed, isNull);
    });

    testWidgets('los niveles se añaden, se renombran y se quitan', (
      tester,
    ) async {
      await openTeam(tester);
      expect(find.text('NIVELES'), findsOneWidget);
      // Camila es sénior; júnior no lo es nadie.
      expect(find.text('Nadie lo tiene'), findsOneWidget);
      expect(find.text('Lo tiene 1 persona'), findsOneWidget);
      final add = find.widgetWithText(OutlinedButton, 'Añadir');
      expect(tester.widget<OutlinedButton>(add).onPressed, isNull);

      await tester.enterText(
        find.widgetWithText(TextField, 'Nivel nuevo'),
        ' Máster ',
      );
      await tester.pump();
      await reach(tester, add);
      expect(team.levels.map((level) => level.name), [
        'Junior',
        'Senior',
        'Máster',
      ]);
      expect(find.text('Máster'), findsOneWidget);

      // Cambiarle el nombre al primero.
      await reach(tester, find.text('Cambiar nombre').first);
      await tester.enterText(
        find.widgetWithText(TextField, 'Junior'),
        'Aprendiz',
      );
      await tester.pump();
      await reach(tester, find.widgetWithText(FilledButton, 'Guardar'));
      expect(team.levels.first.name, 'Aprendiz');
      expect(find.text('Aprendiz'), findsOneWidget);

      // El que tiene alguien no se puede quitar, y se dice.
      team.failure = const SettingsFailure(SettingsFailureReason.levelInUse);
      await reach(tester, find.text('Quitar').at(1));
      expect(
        find.text('Lo tiene alguien del equipo: cámbiale el nivel antes.'),
        findsOneWidget,
      );
      expect(team.levels.length, 3);

      await reach(tester, find.text('Quitar').first);
      expect(team.levels.map((level) => level.name), ['Senior', 'Máster']);
      expect(find.text('Aprendiz'), findsNothing);
    });

    Future<void> openCatalog(WidgetTester tester) async {
      await pumpSettings(tester);
      await tester.tap(find.text('Catálogo'));
      await tester.pumpAndSettle();
    }

    final priceField = find.widgetWithText(
      TextField,
      'Precio (${currencySymbol('PEN')})',
    );

    testWidgets(
      'el catálogo sale por categorías, con lo que dura y lo que cuesta',
      (tester) async {
        await openCatalog(tester);
        // Una tarjeta por categoría, con cuántos se ofrecen en ella.
        expect(find.text('Faciales'), findsOneWidget);
        expect(find.text('2 servicios'), findsOneWidget);
        expect(find.text('1 servicio'), findsOneWidget);
        expect(find.text('Limpieza facial'), findsOneWidget);
        expect(find.text('60 min'), findsOneWidget);
        expect(find.text(moneyText(120, 'PEN')), findsOneWidget);
        // El que tiene variantes y el que va por fases no dicen una duración.
        expect(find.text('Con variantes'), findsOneWidget);
        expect(find.text('Por fases'), findsOneWidget);
        // Lo que ya no se ofrece no sale hasta que se pide.
        expect(find.text('Peeling antiguo'), findsNothing);
        await reach(
          tester,
          find.text('Ver también lo que ya no se ofrece (1)'),
        );
        expect(find.text('Peeling antiguo'), findsOneWidget);

        await reach(tester, find.text('Productos'));
        expect(find.text('Cosmética'), findsOneWidget);
        expect(find.text('1 producto'), findsOneWidget);
        expect(find.text('Sérum de vitamina C'), findsOneWidget);
        expect(find.text('Limpieza facial'), findsNothing);
      },
    );

    testWidgets(
      'dar de alta un servicio: nombre, categoría, precio, duración y quién lo hace',
      (tester) async {
        await openCatalog(tester);
        await reach(tester, find.text('Nuevo servicio'));
        expect(find.text('LO ESENCIAL'), findsOneWidget);
        // Lo que solo tiene un servicio guardado todavía no sale, y se dice por qué.
        expect(find.text('Variantes'), findsNothing);
        expect(
          find.text(
            'Guárdalo y podrás ponerle variantes, tiempos, adelanto y lo que pide.',
          ),
          findsOneWidget,
        );
        expect(canSave(tester), isFalse);

        await tester.enterText(
          find.widgetWithText(TextField, 'Nombre'),
          ' Masaje relajante ',
        );
        await tester.pump();
        // La categoría falta, y se dice como lo demás.
        expect(find.text('Elige su categoría.'), findsOneWidget);
        await reach(tester, find.text('Faciales'));
        expect(find.text('Elige su categoría.'), findsNothing);
        // Precio y duración faltan todavía, y se dice.
        expect(find.text('Escribe el precio: 120 o 120,50.'), findsOneWidget);
        expect(find.text('Di cuánto dura, en minutos.'), findsOneWidget);
        expect(canSave(tester), isFalse);

        await tester.enterText(priceField, '110,50');
        await tester.enterText(
          find.widgetWithText(TextField, 'Duración (minutos)'),
          '45',
        );
        await tester.pump();
        // Ya vale, pero sin nadie que lo haga no se podrá reservar: se avisa.
        expect(canSave(tester), isTrue);
        expect(
          find.text('Sin nadie marcado, este servicio no se puede reservar.'),
          findsOneWidget,
        );
        await reach(tester, find.text('Camila Torres').first);
        expect(
          find.text('Sin nadie marcado, este servicio no se puede reservar.'),
          findsNothing,
        );
        await save(tester);

        expect(
          catalog.serviceNamed('Masaje relajante'),
          const ServiceBasics(
            name: 'Masaje relajante',
            categoryId: 'c1',
            price: 110.5,
            durationMinutes: 45,
            professionalIds: {'pr1'},
            active: true,
          ),
        );
        expect(catalogChanged, 1);
        // Ya existe: su ficha lleva su nombre y enseña lo que solo tiene un servicio
        // guardado, plegado y con lo que tiene puesto cada parte.
        // (El nombre sale dos veces: en el título y en su campo.)
        expect(find.text('Masaje relajante'), findsNWidgets(2));
        expect(find.text('Variantes'), findsOneWidget);
        expect(find.text('Sin variantes'), findsOneWidget);
        expect(find.text('Precio según quién lo hace'), findsOneWidget);
        expect(find.text('El mismo para todo el equipo'), findsOneWidget);
        expect(
          tester
              .widget<TextField>(find.widgetWithText(TextField, 'Nombre'))
              .controller!
              .text,
          'Masaje relajante',
        );
      },
    );

    testWidgets(
      'con variantes la duración puede faltar, y por fases no se pide',
      (tester) async {
        await openCatalog(tester);
        await reach(tester, find.text('Depilación láser'));
        expect(find.text('Tiene variantes: Axilas · Piernas.'), findsOneWidget);
        await tester.enterText(priceField, '85');
        await tester.pump();
        await save(tester);
        expect(catalog.serviceNamed('Depilación láser').price, 85);
        expect(
          catalog.serviceNamed('Depilación láser').durationMinutes,
          isNull,
        );

        await reach(tester, find.widgetWithText(TextButton, 'Catálogo'));
        await reach(tester, find.text('Tinte'));
        expect(find.text('Va por fases: 80 minutos en total.'), findsOneWidget);
        expect(
          find.widgetWithText(TextField, 'Duración (minutos)'),
          findsNothing,
        );
      },
    );

    testWidgets(
      'lo que ya no se ofrece se retira y se recupera, y un nombre repetido se dice',
      (tester) async {
        await openCatalog(tester);
        await reach(tester, find.text('Limpieza facial'));

        catalog.failure = const SettingsFailure(
          SettingsFailureReason.catalogNameTaken,
        );
        await tester.enterText(
          find.widgetWithText(TextField, 'Nombre'),
          'Tinte',
        );
        await tester.pump();
        await save(tester);
        expect(
          find.text('Ya hay otro con ese nombre en esa categoría.'),
          findsOneWidget,
        );
        expect(catalog.serviceNamed('Limpieza facial').active, isTrue);

        // Se retira como está guardado, no con lo que había a medio escribir.
        await reach(
          tester,
          find.widgetWithText(TextButton, 'Retirar del catálogo'),
        );
        expect(catalog.serviceNamed('Limpieza facial').active, isFalse);
        // Que está retirado es un estado, junto a su nombre; el botón dice lo que hace.
        expect(find.text('Retirado'), findsOneWidget);
        await reach(tester, find.text('Volver a ofrecer'));
        expect(find.text('Retirado'), findsNothing);
        expect(catalog.serviceNamed('Limpieza facial').active, isTrue);
        expect(catalogChanged, 2);
      },
    );

    testWidgets('las variantes se añaden, se cambian y se quitan', (
      tester,
    ) async {
      await openCatalog(tester);
      await reach(tester, find.text('Depilación láser'));
      // Cerrada dice las que tiene; se abre para cambiarlas.
      expect(find.text('Axilas · Piernas'), findsOneWidget);
      await reach(tester, find.text('Variantes'));
      expect(find.text('Axilas'), findsOneWidget);
      expect(find.text('20 min'), findsOneWidget);
      expect(find.text(moneyText(250, 'PEN')), findsOneWidget);
      List<ServiceVariant> variants() => catalog.sheetOf('s2').variants;
      // Con el formulario de la variante abierto, su botón es el segundo de la ficha.
      final saveVariant = find.widgetWithText(FilledButton, 'Guardar').at(1);

      await reach(tester, find.text('Añadir una variante'));
      expect(tester.widget<FilledButton>(saveVariant).onPressed, isNull);
      await tester.enterText(
        find.widgetWithText(TextField, 'Nombre de la variante'),
        ' Medias piernas ',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Duración (minutos)').last,
        '40',
      );
      await tester.pump();
      await reach(tester, saveVariant);
      expect(variants().map((variant) => variant.name), [
        'Axilas',
        'Piernas',
        'Medias piernas',
      ]);
      expect(variants().last.durationMinutes, 40);
      // Sin precio propio: cuesta lo que el servicio, y se dice.
      expect(variants().last.price, isNull);
      expect(find.text('Como el servicio'), findsOneWidget);
      expect(catalogChanged, 1);

      // Cambiarle el precio a la primera.
      await reach(tester, find.text('Cambiar').first);
      await tester.enterText(priceField.last, '85,50');
      await tester.pump();
      await reach(tester, saveVariant);
      expect(variants().first.price, 85.5);
      expect(variants().first.id, 'v1');

      // Quitar la última.
      await reach(tester, find.text('Quitar').last);
      expect(variants().map((variant) => variant.name), ['Axilas', 'Piernas']);
      expect(catalogChanged, 3);
    });

    testWidgets('una variante lleva su precio por nivel y sus fases propias', (
      tester,
    ) async {
      await openCatalog(tester);
      await reach(tester, find.text('Depilación láser'));
      await reach(tester, find.text('Variantes'));
      List<ServiceVariant> variants() => catalog.sheetOf('s2').variants;
      final saveVariant = find.widgetWithText(FilledButton, 'Guardar').at(1);

      await reach(tester, find.text('Cambiar').first);
      // El centro tiene niveles: esta variante puede costar distinto según quién la haga.
      await tester.enterText(find.widgetWithText(TextField, 'Senior'), '120');
      // Un precio a medio escribir no se guarda como «sin precio».
      await tester.enterText(find.widgetWithText(TextField, 'Junior'), 'x');
      await tester.pump();
      expect(tester.widget<FilledButton>(saveVariant).onPressed, isNull);
      await tester.enterText(find.widgetWithText(TextField, 'Junior'), '');
      await tester.pump();

      // Con fases propias nace con lo más corriente, y ya no dice otra duración: queda
      // solo el campo de la del servicio.
      final durations = find.widgetWithText(TextField, 'Duración (minutos)');
      expect(durations, findsNWidgets(2));
      await reach(tester, find.text('Con fases propias'));
      expect(durations, findsOneWidget);
      await reach(tester, saveVariant);

      final saved = variants().first;
      expect(saved.levelPrices, {'l2': 120.0});
      expect(saved.phases, const [
        ServicePhase(kind: PhaseKind.work, minutes: 30),
        ServicePhase(kind: PhaseKind.wait, minutes: 20),
        ServicePhase(kind: PhaseKind.work, minutes: 20),
      ]);
      expect(saved.durationMinutes, isNull);
      // Cerrada, su fila lo dice.
      expect(find.text('Por fases'), findsOneWidget);

      // Al volver a abrirla está lo guardado, y se le pueden quitar las fases.
      await reach(tester, find.text('Cambiar').first);
      expect(
        tester
            .widget<TextField>(find.widgetWithText(TextField, 'Senior'))
            .controller!
            .text,
        '120',
      );
      await reach(tester, find.text('Sin fases propias'));
      await reach(tester, saveVariant);
      expect(variants().first.phases, isEmpty);
    });

    testWidgets('el precio cambia por nivel y por persona', (tester) async {
      await openCatalog(tester);
      await reach(tester, find.text('Limpieza facial'));
      await reach(tester, find.text('Precio según quién lo hace'));
      // El campo de cada cual está en su fila; el nombre de quien lo hace sale también
      // arriba, en «Quién lo hace»: la fila de precios es la última.
      Finder priceOf(String name) => find.descendant(
        of: find
            .ancestor(of: find.text(name).last, matching: find.byType(Row))
            .first,
        matching: find.byType(TextField),
      );
      // Con su parte abierta, el segundo botón de guardar es el de los precios.
      final savePrices = find.widgetWithText(FilledButton, 'Guardar').at(1);
      expect(tester.widget<FilledButton>(savePrices).onPressed, isNull);

      await tester.enterText(priceOf('Senior'), '140');
      await tester.enterText(priceOf('Camila Torres'), 'caro');
      await tester.pump();
      // Lo que no es un precio se dice, y no se guarda.
      expect(find.text('Escribe el precio: 120 o 120,50.'), findsOneWidget);
      expect(tester.widget<FilledButton>(savePrices).onPressed, isNull);

      await tester.enterText(priceOf('Camila Torres'), '150');
      await tester.pump();
      await reach(tester, savePrices);
      expect(catalog.sheetOf('s1').levelPrices, {'l2': 140.0});
      expect(catalog.sheetOf('s1').professionalPrices, {'pr1': 150.0});
      expect(catalogChanged, 1);

      // Vaciar un campo le quita su precio propio: vuelve al del servicio.
      await tester.enterText(priceOf('Senior'), '');
      await tester.pump();
      await reach(tester, savePrices);
      expect(catalog.sheetOf('s1').levelPrices, isEmpty);
      expect(catalog.sheetOf('s1').professionalPrices, {'pr1': 150.0});

      // Al cerrarla dice cuántos precios propios tiene.
      await reach(tester, find.text('Precio según quién lo hace'));
      expect(find.text('1 precio distinto'), findsOneWidget);
    });

    testWidgets(
      'un servicio pasa a ir por fases, con su limpieza y sus días entre sesiones',
      (tester) async {
        await openCatalog(tester);
        await reach(tester, find.text('Limpieza facial'));
        expect(find.text('De un tirón'), findsOneWidget);
        await reach(tester, find.text('Tiempos'));
        // Con su parte abierta, el segundo botón de guardar es el de los tiempos.
        final saveTiming = find.widgetWithText(FilledButton, 'Guardar').at(1);
        expect(tester.widget<FilledButton>(saveTiming).onPressed, isNull);

        // Por fases nace con lo más corriente: trabajar, esperar y volver a trabajar.
        await reach(tester, find.text('Por fases'));
        expect(find.text('En total: 70 minutos'), findsOneWidget);
        await tester.enterText(
          find.widgetWithText(TextField, 'Minutos').at(1),
          '40',
        );
        await tester.pump();
        expect(find.text('En total: 90 minutos'), findsOneWidget);

        // Tiene que empezar trabajando.
        await reach(tester, find.text('Espera').first);
        expect(
          find.text(
            'Cada fase necesita sus minutos, y la primera y la última son de trabajo.',
          ),
          findsOneWidget,
        );
        expect(tester.widget<FilledButton>(saveTiming).onPressed, isNull);
        await reach(tester, find.text('Trabajo').first);

        // Con limpieza se puede decir que ocupa también a quien atiende.
        expect(find.byType(Switch), findsNothing);
        await tester.enterText(
          find.widgetWithText(TextField, 'Limpieza después (minutos)'),
          '10',
        );
        await tester.pump();
        await reach(tester, find.byType(Switch));
        await tester.enterText(
          find.widgetWithText(TextField, 'Días entre sesiones (opcional)'),
          '28',
        );
        await tester.pump();
        await reach(tester, saveTiming);

        expect(
          catalog.sheetOf('s1').timing,
          const ServiceTiming(
            phases: [
              ServicePhase(kind: PhaseKind.work, minutes: 30),
              ServicePhase(kind: PhaseKind.wait, minutes: 40),
              ServicePhase(kind: PhaseKind.work, minutes: 20),
            ],
            cleanupMinutes: 10,
            cleanupBusy: true,
            minDaysBetween: 28,
          ),
        );
        expect(catalogChanged, 1);
        // Arriba, lo esencial ya no pide duración: es lo que suman las fases.
        expect(find.text('Va por fases: 90 minutos en total.'), findsOneWidget);
        // Cerrada lo cuenta en una línea.
        await reach(tester, find.text('Tiempos'));
        expect(
          find.text(
            'Por fases, 90 min · limpieza de 10 min · 28 días entre sesiones',
          ),
          findsOneWidget,
        );
        await reach(tester, find.text('Tiempos'));

        // Y puede volver a ir de un tirón.
        await reach(tester, find.text('De un tirón'));
        await reach(tester, saveTiming);
        expect(catalog.sheetOf('s1').timing.phased, isFalse);
        expect(catalog.sheetOf('s1').timing.cleanupMinutes, 10);
      },
    );

    testWidgets('el adelanto: ninguno, un importe o un porcentaje', (
      tester,
    ) async {
      await openCatalog(tester);
      await reach(tester, find.text('Limpieza facial'));
      expect(find.text('Sin adelanto'), findsOneWidget);
      await reach(tester, find.text('Adelanto'));
      // Con su parte abierta, el segundo botón de guardar es el del adelanto.
      final saveDeposit = find.widgetWithText(FilledButton, 'Guardar').at(1);
      expect(tester.widget<FilledButton>(saveDeposit).onPressed, isNull);

      await reach(tester, find.text('Un porcentaje'));
      await tester.enterText(
        find.widgetWithText(TextField, 'Porcentaje (%)'),
        '150',
      );
      await tester.pump();
      expect(find.text('Más de 0 y hasta 100.'), findsOneWidget);
      expect(tester.widget<FilledButton>(saveDeposit).onPressed, isNull);

      await tester.enterText(
        find.widgetWithText(TextField, 'Porcentaje (%)'),
        '30',
      );
      await tester.pump();
      await reach(tester, saveDeposit);
      expect(
        catalog.sheetOf('s1').deposit,
        const ServiceDeposit(kind: DepositKind.percent, value: 30),
      );
      await reach(tester, find.text('Adelanto'));
      expect(find.text('30 % del precio'), findsOneWidget);
      await reach(tester, find.text('Adelanto'));

      // El mismo número, ahora como importe.
      await reach(tester, find.text('Un importe'));
      expect(
        find.widgetWithText(TextField, 'Importe (${currencySymbol('PEN')})'),
        findsOneWidget,
      );
      await reach(tester, saveDeposit);
      expect(
        catalog.sheetOf('s1').deposit,
        const ServiceDeposit(kind: DepositKind.fixed, value: 30),
      );

      await reach(tester, find.text('Sin adelanto'));
      await reach(tester, saveDeposit);
      expect(catalog.sheetOf('s1').deposit, ServiceDeposit.none);
      expect(catalogChanged, 3);
    });

    testWidgets(
      'los espacios y las máquinas se añaden, se renombran y se quitan',
      (tester) async {
        await pumpSettings(tester);
        await tester.tap(find.text('Espacios y máquinas'));
        await tester.pumpAndSettle();
        expect(find.text('ESPACIOS'), findsOneWidget);
        expect(find.text('MÁQUINAS'), findsOneWidget);
        expect(find.text('Cabina 1'), findsOneWidget);
        expect(find.text('Láser diodo'), findsOneWidget);
        // Cada lista tiene su campo y su botón: primero los espacios, después las máquinas.
        final add = find.widgetWithText(OutlinedButton, 'Añadir');
        expect(tester.widget<OutlinedButton>(add.first).onPressed, isNull);

        await tester.enterText(
          find.widgetWithText(TextField, 'Espacio nuevo'),
          ' Sala láser ',
        );
        await tester.pump();
        await reach(tester, add.first);
        expect(resources.namesOf(ResourceKind.room), [
          'Cabina 1',
          'Cabina 2',
          'Sala láser',
        ]);
        expect(find.text('Sala láser'), findsOneWidget);

        await tester.enterText(
          find.widgetWithText(TextField, 'Máquina nueva'),
          'Radiofrecuencia',
        );
        await tester.pump();
        await reach(tester, add.last);
        expect(resources.namesOf(ResourceKind.equipment), [
          'Láser diodo',
          'Radiofrecuencia',
        ]);

        await reach(tester, find.text('Cambiar nombre').first);
        await tester.enterText(
          find.widgetWithText(TextField, 'Cabina 1'),
          'Cabina A',
        );
        await tester.pump();
        await reach(tester, find.widgetWithText(FilledButton, 'Guardar'));
        expect(resources.namesOf(ResourceKind.room).first, 'Cabina A');

        // Lo que un servicio necesita no se puede quitar, y se dice.
        resources.failure = const SettingsFailure(
          SettingsFailureReason.resourceInUse,
        );
        await reach(tester, find.text('Quitar').last);
        expect(
          find.text(
            'Lo necesita algún servicio que se ofrece: cámbialo antes en su ficha.',
          ),
          findsOneWidget,
        );
        expect(resources.namesOf(ResourceKind.equipment).length, 2);

        await reach(tester, find.text('Quitar').last);
        expect(resources.namesOf(ResourceKind.equipment), ['Láser diodo']);
      },
    );

    testWidgets(
      'un bloqueo dice qué, desde cuándo y hasta cuándo, y se quita',
      (tester) async {
        await pumpSettings(tester);
        await tester.tap(find.text('Espacios y máquinas'));
        await tester.pumpAndSettle();
        expect(find.text('BLOQUEOS'), findsOneWidget);
        final confirm = find.widgetWithText(FilledButton, 'Bloquear');

        await reach(tester, find.text('Bloquear un espacio o una máquina'));
        // Hasta que no se dice qué, no vale.
        expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
        // El nombre sale también arriba, en la lista de espacios: el de abajo es el de
        // elegir.
        await reach(tester, find.text('Cabina 2').last);
        expect(tester.widget<FilledButton>(confirm).onPressed, isNotNull);

        // Del lunes 23 a las 9...
        pickedDate = DateTime(2026, 11, 23);
        await reach(tester, find.widgetWithText(OutlinedButton, 'Desde'));
        // ... y si acabara ese mismo día a las 7, antes de empezar, no vale.
        pickedTime = 7 * 60;
        await reach(tester, find.widgetWithText(OutlinedButton, 'A las').last);
        expect(
          find.text('Tiene que acabar después de empezar.'),
          findsOneWidget,
        );
        expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
        // Hasta el viernes 27, sí.
        pickedDate = DateTime(2026, 11, 27);
        await reach(tester, find.widgetWithText(OutlinedButton, 'Hasta'));
        expect(find.text('Tiene que acabar después de empezar.'), findsNothing);

        await tester.enterText(
          find.widgetWithText(TextField, 'Motivo (opcional)'),
          ' Obras ',
        );
        schedule.affected = 2;
        await reach(tester, confirm);

        final block = resources.blocksNow.single.data;
        expect(block.kind, ResourceKind.room);
        expect(block.resourceId, 'r2');
        expect(block.from, DateTime(2026, 11, 23, 9));
        expect(block.to, DateTime(2026, 11, 27, 7));
        expect(block.reason, 'Obras');
        expect(
          find.text(spanLabel('es', block.from, block.to)),
          findsOneWidget,
        );
        expect(find.text('Obras'), findsOneWidget);
        // Bloquear no cancela citas: se dice cuántas han quedado encima.
        expect(schedule.reviewed, (block.from, block.to));
        expect(
          find.textContaining('2 citas ya reservadas de esos días'),
          findsOneWidget,
        );

        await reach(tester, find.text('Quitar').last);
        expect(resources.blocksNow, isEmpty);
        expect(find.text('Obras'), findsNothing);
      },
    );

    testWidgets(
      'las preguntas de un tratamiento se ofrecen como un añadido al cuestionario del centro',
      (tester) async {
        await openCatalog(tester);
        documents.all.add(
          CenterTemplate(
            id: 't-coloracion',
            kind: TemplateKind.treatmentQuestions,
            name: 'Coloración',
            active: true,
            libraryUpdate: false,
            current: TemplateVersion(
              number: 1,
              content: const TemplateContent(body: ''),
              publishedOn: DateTime(2026, 11, 12),
            ),
          ),
        );
        await reach(tester, find.text('Limpieza facial'));
        await reach(tester, find.text('Qué pide'));

        // No parece un segundo cuestionario de salud: es el del centro, más esas preguntas.
        expect(
          find.widgetWithText(OptionButton, 'Solo el del centro'),
          findsOneWidget,
        );
        expect(
          find.widgetWithText(
            OptionButton,
            'El del centro + preguntas de «Coloración»',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('un servicio dice qué pide a la clienta', (tester) async {
      await openCatalog(tester);
      await reach(tester, find.text('Limpieza facial'));
      expect(find.text('No pide nada'), findsOneWidget);
      await reach(tester, find.text('Qué pide'));
      final save = find.widgetWithText(FilledButton, 'Guardar').last;
      Finder option(String label) => find.widgetWithText(OptionButton, label);
      ServiceRequirements asked() => catalog.sheetOf('s1').requirements;
      expect(tester.widget<FilledButton>(save).onPressed, isNull);

      await reach(tester, option('Nombre y teléfono'));
      // Solo se ofrecen los documentos publicados: el que es un borrador, no.
      expect(option('Microblading'), findsNothing);
      await reach(tester, option('Depilación láser'));
      // Con consentimiento el registro no se elige: tiene que ser completo.
      expect(
        find.textContaining(
          'Con consentimiento hace falta el registro completo',
        ),
        findsOneWidget,
      );
      expect(tester.widget<OptionButton>(option('Sin registro')).onTap, isNull);
      expect(
        tester.widget<OptionButton>(option('Registro completo')).selected,
        isTrue,
      );
      await reach(tester, option('Solo el del centro'));
      await reach(tester, option('Recomendadas'));
      await reach(tester, option('Sesión de láser'));
      await reach(tester, save);

      expect(
        asked(),
        const ServiceRequirements(
          registration: RegistrationLevel.full,
          healthQuestionnaire: true,
          photos: PhotosPolicy.recommended,
          consentId: 't2',
          notesId: 'n1',
        ),
      );
      expect(find.text('Guardado'), findsOneWidget);
      expect(catalogChanged, 1);
      // Cerrada lo cuenta en una línea.
      await reach(tester, find.text('Qué pide'));
      expect(
        find.text(
          'Registro completo · Consentimiento · Cuestionario de salud · '
          'Fotos de la sesión',
        ),
        findsOneWidget,
      );
      await reach(tester, find.text('Qué pide'));

      // Se le quita el consentimiento: el registro vuelve a elegirse.
      await reach(tester, option('Sin consentimiento'));
      await reach(tester, option('Sin registro'));
      await reach(tester, option('Texto libre'));
      await reach(tester, save);
      expect(asked().consentId, isNull);
      expect(asked().notesId, isNull);
      expect(asked().registration, RegistrationLevel.walkIn);
      expect(asked().healthQuestionnaire, isTrue);
    });

    testWidgets('si pide el cuestionario y el centro no tiene, se avisa', (
      tester,
    ) async {
      await openCatalog(tester);
      // El centro deja de tener cuestionario de salud, y no tiene consentimientos que
      // se puedan pedir.
      documents.all = [
        for (final template in documents.all)
          if (template.id == 't3') template,
      ];
      await reach(tester, find.text('Limpieza facial'));
      await reach(tester, find.text('Qué pide'));
      expect(
        find.textContaining('No tienes ningún consentimiento publicado'),
        findsOneWidget,
      );
      expect(
        find.textContaining('no tiene un cuestionario de salud publicado'),
        findsNothing,
      );
      await reach(
        tester,
        find.widgetWithText(OptionButton, 'Solo el del centro'),
      );
      expect(
        find.textContaining('no tiene un cuestionario de salud publicado'),
        findsOneWidget,
      );
    });

    testWidgets(
      'sin ficha clínica un servicio pide el registro y su consentimiento',
      (tester) async {
        await pumpSettings(
          tester,
          clinicalRecord: false,
          clinicalPhotos: false,
        );
        await tester.tap(find.text('Catálogo'));
        await tester.pumpAndSettle();
        await reach(tester, find.text('Limpieza facial'));
        await reach(tester, find.text('Qué pide'));
        expect(find.text('Registro de la clienta'), findsOneWidget);
        // El consentimiento no es de la ficha: lo pide cualquier centro.
        expect(find.text('Sin consentimiento'), findsOneWidget);
        expect(find.text('Solo el del centro'), findsNothing);
        expect(find.text('Fotos de la sesión'), findsNothing);
        expect(find.text('Texto libre'), findsNothing);
      },
    );

    testWidgets('un servicio dice dónde se hace y qué necesita', (
      tester,
    ) async {
      await openCatalog(tester);
      await reach(tester, find.text('Limpieza facial'));
      expect(find.text('No ocupa espacio ni máquinas'), findsOneWidget);
      await reach(tester, find.text('Dónde y con qué'));
      // Con su parte abierta, el segundo botón de guardar es el suyo.
      final saveResources = find.widgetWithText(FilledButton, 'Guardar').at(1);
      expect(tester.widget<FilledButton>(saveResources).onPressed, isNull);

      await reach(tester, find.text('Cabina 1'));
      await reach(tester, find.text('Cabina 2'));
      await reach(tester, find.text('Láser diodo'));
      // Desmarcar una la quita: el espacio es una alternativa, no una obligación.
      await reach(tester, find.text('Cabina 2'));
      await reach(tester, saveResources);

      expect(catalog.sheetOf('s1').roomIds, {'r1'});
      expect(catalog.sheetOf('s1').equipmentIds, {'q1'});
      expect(catalogChanged, 1);
      await reach(tester, find.text('Dónde y con qué'));
      expect(find.text('Cabina 1 · Láser diodo'), findsOneWidget);
    });

    testWidgets(
      'una parte cerrada conserva lo escrito, y al salir se pregunta por ello',
      (tester) async {
        await openCatalog(tester);
        await reach(tester, find.text('Limpieza facial'));
        await reach(tester, find.text('Adelanto'));
        await reach(tester, find.text('Un porcentaje'));
        await tester.enterText(
          find.widgetWithText(TextField, 'Porcentaje (%)'),
          '25',
        );
        await tester.pump();

        // Se cierra sin guardar: no se ve, pero sigue ahí.
        await reach(tester, find.text('Adelanto'));
        expect(find.widgetWithText(TextField, 'Porcentaje (%)'), findsNothing);
        await reach(tester, find.widgetWithText(TextButton, 'Catálogo'));
        expect(find.text('Hay cambios sin guardar'), findsOneWidget);
        await tester.tap(find.text('Seguir aquí'));
        await tester.pumpAndSettle();

        await reach(tester, find.text('Adelanto'));
        expect(
          tester
              .widget<TextField>(
                find.widgetWithText(TextField, 'Porcentaje (%)'),
              )
              .controller!
              .text,
          '25',
        );
        expect(catalog.sheetOf('s1').deposit, ServiceDeposit.none);
      },
    );

    testWidgets(
      'lo que se quedó sin categoría sale aparte, y para volver a ofrecerlo hay que darle una',
      (tester) async {
        await pumpSettings(tester);
        // El peeling ya no se ofrece, y su categoría se quitó después.
        catalog.sheets = [
          for (final sheet in catalog.sheets)
            sheet.id == 's4'
                ? ServiceSheet(
                    id: 's4',
                    basics: const ServiceBasics(
                      name: 'Peeling antiguo',
                      categoryId: 'quitada',
                      price: 90,
                      durationMinutes: 45,
                      professionalIds: {},
                      active: false,
                    ),
                    variants: sheet.variants,
                    timing: sheet.timing,
                    deposit: sheet.deposit,
                    levelPrices: sheet.levelPrices,
                    professionalPrices: sheet.professionalPrices,
                    roomIds: sheet.roomIds,
                    equipmentIds: sheet.equipmentIds,
                  )
                : sheet,
        ];
        await tester.tap(find.text('Catálogo'));
        await tester.pumpAndSettle();

        await reach(
          tester,
          find.text('Ver también lo que ya no se ofrece (1)'),
        );
        expect(find.text('Sin categoría'), findsOneWidget);
        await reach(tester, find.text('Peeling antiguo'));

        // Sin categoría elegida no puede volver.
        final again = find.widgetWithText(OutlinedButton, 'Volver a ofrecer');
        expect(tester.widget<OutlinedButton>(again).onPressed, isNull);
        await reach(tester, find.text('Depilación'));
        await reach(tester, again);
        expect(catalog.serviceNamed('Peeling antiguo').active, isTrue);
        expect(catalog.serviceNamed('Peeling antiguo').categoryId, 'c2');
      },
    );

    testWidgets('las categorías se añaden, se renombran y se quitan', (
      tester,
    ) async {
      await openCatalog(tester);
      // El campo no está a la vista hasta que se pide una categoría nueva.
      expect(find.widgetWithText(TextField, 'Categoría nueva'), findsNothing);
      await reach(tester, find.text('Nueva categoría'));
      final create = find.widgetWithText(OutlinedButton, 'Crear');
      expect(tester.widget<OutlinedButton>(create).onPressed, isNull);

      await tester.enterText(
        find.widgetWithText(TextField, 'Categoría nueva'),
        ' Corporales ',
      );
      await tester.pump();
      await reach(tester, create);
      expect(catalog.categories.last.name, 'Corporales');
      expect(catalog.categories.last.kind, CatalogKind.service);
      expect(find.text('Corporales'), findsOneWidget);
      expect(find.text('Sin servicios'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Categoría nueva'), findsNothing);

      // La que tiene servicios dentro no se puede quitar: se dice, en vez de dejar un
      // botón que falla.
      await reach(tester, find.byTooltip('Cambiar la categoría Faciales'));
      expect(find.text('Quitar la categoría'), findsNothing);
      expect(
        find.text(
          'Para quitarla, pasa antes lo que tiene a otra categoría, o retíralo.',
        ),
        findsOneWidget,
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Nombre de la categoría'),
        'Rostro',
      );
      await tester.pump();
      await reach(tester, find.widgetWithText(FilledButton, 'Guardar'));
      expect(catalog.categories.first.name, 'Rostro');

      // Si aun así el servidor dice que está en uso, se dice en su tarjeta.
      catalog.failure = const SettingsFailure(
        SettingsFailureReason.categoryInUse,
      );
      await reach(tester, find.byTooltip('Cambiar la categoría Corporales'));
      await reach(tester, find.text('Quitar la categoría'));
      expect(
        find.text(
          'Tiene servicios o productos dentro: quítalos o cámbialos de categoría antes.',
        ),
        findsOneWidget,
      );
      expect(catalog.categories.length, 4);

      // La vacía, sí. Y en la otra lista, las categorías son de productos.
      await reach(tester, find.text('Quitar la categoría'));
      expect(catalog.categories.map((category) => category.name), [
        'Rostro',
        'Depilación',
        'Cosmética',
      ]);
      await reach(tester, find.text('Productos'));
      await reach(tester, find.text('Nueva categoría'));
      await tester.enterText(
        find.widgetWithText(TextField, 'Categoría nueva'),
        'Accesorios',
      );
      await tester.pump();
      await reach(tester, create);
      expect(catalog.categories.last.kind, CatalogKind.product);
    });

    testWidgets(
      'el catálogo vacío dice por dónde empezar, y la categoría se crea en la ficha',
      (tester) async {
        await pumpSettings(tester);
        catalog
          ..categories = const []
          ..sheets = const []
          ..products = const [];
        await tester.tap(find.text('Catálogo'));
        await tester.pumpAndSettle();

        expect(find.text('Todavía no hay servicios'), findsOneWidget);
        // La acción está en el propio aviso: arriba no se repite.
        expect(find.text('Nuevo servicio'), findsNothing);
        await reach(tester, find.text('Añadir el primer servicio'));

        // Sin categorías, la ficha pide la primera sin tener que salir a crearla.
        expect(find.textContaining('Las categorías ordenan'), findsOneWidget);
        await tester.enterText(
          find.widgetWithText(TextField, 'Nombre'),
          'Corte',
        );
        await tester.pump();
        expect(
          find.text('Escribe su categoría y pulsa Crear.'),
          findsOneWidget,
        );
        await tester.enterText(
          find.widgetWithText(TextField, 'Categoría nueva'),
          ' Cabello ',
        );
        await tester.pump();
        await reach(tester, find.widgetWithText(OutlinedButton, 'Crear'));
        expect(catalog.categories.single.name, 'Cabello');
        // Queda elegida.
        expect(
          tester
              .widget<OptionButton>(
                find.widgetWithText(OptionButton, 'Cabello'),
              )
              .selected,
          isTrue,
        );

        await tester.enterText(priceField, '35');
        await tester.enterText(
          find.widgetWithText(TextField, 'Duración (minutos)'),
          '30',
        );
        await tester.pump();
        await save(tester);
        expect(
          catalog.serviceNamed('Corte').categoryId,
          catalog.categories.single.id,
        );

        // Un nombre de categoría repetido se dice junto al campo.
        await reach(tester, find.text('Nueva categoría'));
        catalog.failure = const SettingsFailure(
          SettingsFailureReason.catalogNameTaken,
        );
        await tester.enterText(
          find.widgetWithText(TextField, 'Categoría nueva'),
          'Cabello',
        );
        await tester.pump();
        await reach(tester, find.widgetWithText(OutlinedButton, 'Crear'));
        expect(
          find.text('Ya hay otro con ese nombre en esa categoría.'),
          findsOneWidget,
        );
        expect(catalog.categories.length, 1);
      },
    );

    testWidgets('lo que se añade desde una categoría nace en ella', (
      tester,
    ) async {
      await openCatalog(tester);
      // Cada tarjeta tiene su fila de añadir: la segunda es la de Depilación.
      await reach(tester, find.text('Añadir un servicio').last);
      expect(
        tester
            .widget<OptionButton>(
              find.widgetWithText(OptionButton, 'Depilación'),
            )
            .selected,
        isTrue,
      );
      // Elegida de entrada, no es todavía un cambio que se pueda perder.
      await reach(tester, find.widgetWithText(TextButton, 'Catálogo'));
      expect(find.text('Hay cambios sin guardar'), findsNothing);
      expect(find.text('Nuevo servicio'), findsOneWidget);
    });

    testWidgets('con muchos servicios se puede buscar entre ellos', (
      tester,
    ) async {
      await pumpSettings(tester);
      // Con pocos no hay buscador: caben a la vista.
      await tester.tap(find.text('Catálogo'));
      await tester.pumpAndSettle();
      expect(find.text('Buscar un servicio'), findsNothing);

      final base = catalog.sheetOf('s1');
      catalog.sheets = [
        ...catalog.sheets,
        for (final (index, name) in const [
          'Hidratación',
          'Dermapen',
          'Peeling químico',
          'Masaje',
          'Drenaje',
        ].indexed)
          ServiceSheet(
            id: 'x$index',
            basics: ServiceBasics(
              name: name,
              categoryId: 'c1',
              price: 90,
              durationMinutes: 45,
              professionalIds: const {'pr1'},
              active: true,
            ),
            variants: base.variants,
            timing: base.timing,
            deposit: base.deposit,
            levelPrices: base.levelPrices,
            professionalPrices: base.professionalPrices,
            roomIds: base.roomIds,
            equipmentIds: base.equipmentIds,
          ),
      ];
      // Al volver al apartado se lee otra vez.
      await tester.tap(find.text('Equipo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Catálogo'));
      await tester.pumpAndSettle();
      final search = find.widgetWithText(TextField, 'Buscar un servicio');
      expect(search, findsOneWidget);

      // Sin distinguir mayúsculas ni tildes; las categorías sin nada no salen.
      await tester.enterText(search, 'QUIMICO');
      await tester.pumpAndSettle();
      expect(find.text('Peeling químico'), findsOneWidget);
      expect(find.text('Limpieza facial'), findsNothing);
      expect(find.text('Depilación'), findsNothing);
      // Buscando solo se mira.
      expect(find.text('Añadir un servicio'), findsNothing);
      expect(find.text('Nueva categoría'), findsNothing);

      await tester.enterText(search, 'zzz');
      await tester.pumpAndSettle();
      expect(find.text('Nada con «zzz».'), findsOneWidget);
    });

    testWidgets('los servicios de una categoría se ordenan con sus flechas', (
      tester,
    ) async {
      await openCatalog(tester);
      final offered = [
        for (final sheet in catalog.sheets)
          if (sheet.basics.active && sheet.basics.categoryId == 'c1') sheet,
      ];
      // Con uno solo en la categoría no hay nada que ordenar.
      expect(offered.length, greaterThan(1));
      final first = offered.first;

      // El primero no sube; baja un puesto.
      expect(
        tester
            .widget<IconButton>(
              find.widgetWithIcon(IconButton, Icons.arrow_upward).first,
            )
            .onPressed,
        isNull,
      );
      await reach(tester, find.byTooltip('Bajar ${first.basics.name}'));

      expect(catalog.moves.single, (id: first.id, step: 1));
    });

    testWidgets('el impuesto se elige si el país ofrece más de uno', (
      tester,
    ) async {
      await pumpSettings(
        tester,
        taxes: const [
          TaxOption(id: 'igv', name: 'Gravado con IGV (18 %)', preferred: true),
          TaxOption(id: 'exo', name: 'Exonerado', preferred: false),
        ],
      );
      await reach(tester, find.text('Catálogo'));
      await reach(tester, find.text('Productos'));
      await reach(tester, find.text('Nuevo producto'));
      expect(find.text('IMPUESTO'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextField, 'Nombre'),
        'Libro de recetas',
      );
      await tester.pump();
      await reach(tester, find.text('Cosmética'));
      await tester.enterText(priceField, '40');
      await tester.pump();
      // Sin tocarlo nace con el que la plataforma marca; aquí se vende exonerado.
      await reach(tester, find.text('Exonerado'));
      await save(tester);

      expect(catalog.products.last.data.taxId, 'exo');
    });

    testWidgets('un producto: nombre, categoría y precio', (tester) async {
      await openCatalog(tester);
      await reach(tester, find.text('Productos'));
      await reach(tester, find.text('Nuevo producto'));
      expect(find.text('LO ESENCIAL'), findsOneWidget);
      expect(canSave(tester), isFalse);

      await tester.enterText(
        find.widgetWithText(TextField, 'Nombre'),
        'Protector solar',
      );
      await tester.pump();
      await reach(tester, find.text('Cosmética'));
      await tester.enterText(priceField, '85');
      await tester.pump();
      // Con un solo impuesto en el país no hay nada que elegir: no se pregunta.
      expect(find.text('IMPUESTO'), findsNothing);
      await save(tester);
      expect(
        catalog.products.last.data,
        const ProductData(
          name: 'Protector solar',
          categoryId: 'p1',
          price: 85,
          active: true,
        ),
      );
      expect(catalogChanged, 1);

      // Uno que ya existe: cambiarle el precio y dejar de venderlo.
      await reach(tester, find.widgetWithText(TextButton, 'Catálogo'));
      await reach(tester, find.text('Sérum de vitamina C'));
      await tester.enterText(priceField, '149,90');
      await tester.pump();
      await save(tester);
      expect(catalog.products.first.data.price, 149.9);
      await reach(
        tester,
        find.widgetWithText(TextButton, 'Retirar del catálogo'),
      );
      expect(catalog.products.first.data.active, isFalse);
      expect(find.text('Retirado'), findsOneWidget);
    });

    testWidgets('los turnos se añaden, se cambian y se quitan', (tester) async {
      await openTeam(tester);
      expect(find.text('TURNOS'), findsOneWidget);
      expect(find.text('Mañana'), findsOneWidget);
      expect(find.text('09:00 – 15:00'), findsOneWidget);
      final save = find.widgetWithText(FilledButton, 'Guardar');

      await reach(tester, find.text('Añadir un turno'));
      // Sin nombre todavía no vale; nace con una mañana corta.
      expect(tester.widget<FilledButton>(save).onPressed, isNull);
      await tester.enterText(
        find.widgetWithText(TextField, 'Nombre del turno'),
        ' Sábado corto ',
      );
      await tester.pump();
      await reach(tester, save);
      expect(staff.shiftsNow.last.name, 'Sábado corto');
      expect(staff.shiftsNow.last.slots.single.opens, 9 * 60);
      expect(find.text('09:00 – 14:00'), findsOneWidget);
      // Añadir un turno no mueve el horario de nadie.
      expect(teamChanged, 0);

      // Cambiarle el nombre al de la mañana: mueve a quien lo tiene, y se dice a cuántas
      // citas ha dejado fuera.
      schedule.affected = 2;
      await reach(tester, find.text('Cambiar').first);
      await tester.enterText(
        find.widgetWithText(TextField, 'Nombre del turno'),
        'Mañanas',
      );
      await tester.pump();
      await reach(tester, save);
      expect(staff.shiftsNow.first.name, 'Mañanas');
      expect(teamChanged, 1);
      expect(
        find.textContaining('2 citas de las próximas dos semanas'),
        findsOneWidget,
      );

      // El que alguien tiene en su horario no se puede quitar, y se dice.
      Finder removeOf(String shift) => find.descendant(
        of: find
            .ancestor(of: find.text(shift), matching: find.byType(Row))
            .first,
        matching: find.text('Quitar'),
      );
      staff.failure = const SettingsFailure(SettingsFailureReason.shiftInUse);
      await reach(tester, removeOf('Mañanas'));
      expect(
        find.text(
          'Está en el horario de alguien del equipo: cámbiaselo antes.',
        ),
        findsOneWidget,
      );
      expect(staff.shiftsNow.length, 3);

      await reach(tester, removeOf('Tarde'));
      expect(staff.shiftsNow.map((shift) => shift.name), [
        'Mañanas',
        'Sábado corto',
      ]);
    });

    testWidgets(
      'los servicios que hace alguien se marcan todos de una vez en su ficha',
      (tester) async {
        await openTeam(tester);
        await reach(tester, find.text('Camila Torres').first);
        expect(find.text('QUÉ SERVICIOS HACE'), findsOneWidget);

        final form = find.byType(TeamServicesForm);
        OptionButton pill(String name) => tester.widget<OptionButton>(
          find.descendant(
            of: form,
            matching: find.widgetWithText(OptionButton, name),
          ),
        );
        final save = find.descendant(
          of: form,
          matching: find.widgetWithText(FilledButton, 'Guardar'),
        );

        // Por categorías, con lo que ya tenía marcado en el catálogo.
        expect(
          find.descendant(of: form, matching: find.text('Faciales')),
          findsOneWidget,
        );
        expect(pill('Limpieza facial').selected, isTrue);
        expect(pill('Depilación láser').selected, isFalse);
        expect(tester.widget<FilledButton>(save).onPressed, isNull);

        await reach(
          tester,
          find.descendant(of: form, matching: find.text('Depilación láser')),
        );
        await reach(tester, save);
        expect(team.services['e1'], {'s1', 's2'});
        expect(
          find.descendant(of: form, matching: find.text('Guardado')),
          findsOneWidget,
        );

        // Quien no atiende no hace servicios.
        await reach(tester, find.widgetWithText(TextButton, 'Equipo'));
        await reach(tester, find.text('Rosa Mendoza'));
        expect(find.text('QUÉ SERVICIOS HACE'), findsNothing);
      },
    );

    testWidgets(
      'quien atiende sigue el horario del centro, y se le puede poner uno propio que rota',
      (tester) async {
        await openTeam(tester);
        await reach(tester, find.text('Camila Torres').first);
        expect(find.text('SU HORARIO'), findsOneWidget);
        expect(
          find.text('Ahora trabaja cuando abre el centro.'),
          findsOneWidget,
        );
        // En la ficha hay dos formularios con su botón: el segundo es el del horario.
        final save = find.widgetWithText(FilledButton, 'Guardar').at(1);
        expect(tester.widget<FilledButton>(save).onPressed, isNull);

        await reach(tester, find.text('Uno propio'));
        expect(find.text('Ponle un turno al menos a un día.'), findsOneWidget);
        expect(tester.widget<FilledButton>(save).onPressed, isNull);

        // Rota cada dos semanas: los lunes, una de mañana y otra de tarde.
        await reach(tester, find.text('2 semanas'));
        expect(
          find.text('Semana 1 · la del día en que empieza'),
          findsOneWidget,
        );
        await reach(tester, find.text('Mañana').first);
        await reach(tester, find.text('Tarde').at(7));
        // Empieza el lunes.
        pickedDate = DateTime(2026, 11, 23);
        await reach(
          tester,
          find.widgetWithText(
            OutlinedButton,
            dayLabel('es', DateTime(2026, 11, 20)),
          ),
        );
        schedule.affected = 1;
        await reach(tester, save);

        final own = staff.assigned['e1']!;
        expect(own.followsCenter, isFalse);
        expect(own.from, DateTime(2026, 11, 23));
        expect(own.cycleWeeks, 2);
        expect(own.days, {(1, 1): 's1', (2, 1): 's2'});
        expect(teamChanged, 1);
        // Se miran las dos semanas que siguen al día en que empieza, no las de hoy.
        expect(schedule.reviewed, (
          DateTime(2026, 11, 23),
          DateTime(2026, 12, 6),
        ));
        expect(
          find.textContaining(
            '1 cita ya reservada de las dos semanas siguientes a ese día',
          ),
          findsOneWidget,
        );
        expect(
          find.text(
            'Desde el ${dayLabel('es', DateTime(2026, 11, 23))} tendrá un horario propio.',
          ),
          findsOneWidget,
        );

        // Y puede volver al del centro.
        await reach(tester, find.text('El del centro'));
        await reach(tester, save);
        expect(staff.assigned['e1']!.followsCenter, isTrue);
        expect(staff.assigned['e1']!.from, DateTime(2026, 11, 23));
      },
    );

    testWidgets('las ausencias y los cambios se apuntan y se quitan', (
      tester,
    ) async {
      await openTeam(tester);
      await reach(tester, find.text('Camila Torres').first);
      expect(find.text('AUSENCIAS Y CAMBIOS'), findsOneWidget);
      expect(find.text('Nada por delante: sigue su horario.'), findsOneWidget);
      final open = find.text('Añadir una ausencia o un cambio');
      final add = find.widgetWithText(FilledButton, 'Añadir');
      List<StaffException> noted() => staff.exceptionsOf['e1'] ?? const [];

      // Dos semanas de vacaciones en enero, y se dice a cuántas citas deja fuera.
      await reach(tester, open);
      pickedDate = DateTime(2027, 1, 4);
      await reach(tester, find.widgetWithText(OutlinedButton, 'Desde'));
      pickedDate = DateTime(2027, 1, 17);
      await reach(tester, find.widgetWithText(OutlinedButton, 'Hasta'));
      await tester.enterText(
        find.widgetWithText(TextField, 'Motivo (opcional)'),
        ' Viaje ',
      );
      schedule.affected = 3;
      await reach(tester, add);
      expect(noted().single.data.kind, StaffExceptionKind.vacation);
      expect(noted().single.data.from, DateTime(2027, 1, 4));
      expect(noted().single.data.to, DateTime(2027, 1, 17));
      expect(noted().single.data.reason, 'Viaje');
      expect(teamChanged, 1);
      expect(find.text('Vacaciones'), findsOneWidget);
      expect(
        find.text(
          rangeLabel('es', DateTime(2027, 1, 4), DateTime(2027, 1, 17)),
        ),
        findsOneWidget,
      );
      expect(schedule.reviewed, (DateTime(2027, 1, 4), DateTime(2027, 1, 17)));
      expect(
        find.textContaining('3 citas ya reservadas de esos días'),
        findsOneWidget,
      );

      // Un día hace otro turno: hasta que no se dice cuál, no vale.
      await reach(tester, open);
      await reach(tester, find.text('Hace otro turno'));
      expect(tester.widget<FilledButton>(add).onPressed, isNull);
      await reach(tester, find.text('Tarde'));
      await reach(tester, add);
      expect(noted().last.data.kind, StaffExceptionKind.shiftChange);
      expect(noted().last.data.shiftId, 's2');
      expect(find.text('Hace el turno Tarde'), findsOneWidget);

      // Un rato de más: tiene que acabar después de empezar.
      await reach(tester, open);
      await reach(tester, find.text('Hace horas de más'));
      pickedTime = 21 * 60;
      await reach(tester, find.widgetWithText(OutlinedButton, 'A'));
      pickedTime = 22 * 60;
      await reach(tester, find.widgetWithText(OutlinedButton, 'De'));
      expect(find.text('Tiene que acabar después de empezar.'), findsOneWidget);
      expect(tester.widget<FilledButton>(add).onPressed, isNull);
      pickedTime = 17 * 60;
      await reach(tester, find.widgetWithText(OutlinedButton, 'De'));
      await reach(tester, add);
      expect(noted().last.data.kind, StaffExceptionKind.extraHours);
      expect(noted().last.data.extra!.opens, 17 * 60);
      expect(noted().last.data.extra!.closes, 21 * 60);
      // Es de un solo día.
      expect(noted().last.data.to, noted().last.data.from);
      expect(find.text('Horas de más: 17:00 – 21:00'), findsOneWidget);

      // Quitar las vacaciones: esos días vuelve a su horario.
      await reach(tester, find.text('Quitar').first);
      expect(noted().length, 2);
      expect(find.text('Vacaciones'), findsNothing);
    });

    testWidgets('sin turnos no se puede armar un horario propio', (
      tester,
    ) async {
      await openTeam(tester);
      staff.shiftsNow = const [];
      await reach(tester, find.text('Camila Torres').first);

      await reach(tester, find.text('Uno propio'));
      expect(
        find.text(
          'Para un horario propio hacen falta turnos: defínelos en «Equipo», debajo de los niveles.',
        ),
        findsOneWidget,
      );
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Guardar').at(1),
            )
            .onPressed,
        isNull,
      );

      // Ha elegido «Uno propio» y no lo ha guardado: al volver a la lista se le pregunta.
      await reach(tester, find.widgetWithText(TextButton, 'Equipo'));
      expect(find.text('Hay cambios sin guardar'), findsOneWidget);
      await tester.tap(find.text('Seguir aquí'));
      await tester.pumpAndSettle();
      expect(find.text('Uno propio'), findsOneWidget);

      await reach(tester, find.widgetWithText(TextButton, 'Equipo'));
      await tester.tap(find.text('Salir sin guardar'));
      await tester.pumpAndSettle();

      // Quien no atiende no tiene horario que poner.
      await reach(tester, find.text('Rosa Mendoza'));
      expect(find.text('SU HORARIO'), findsNothing);
    });

    testWidgets('un PIN que ya tiene otra persona se dice', (tester) async {
      await openTeam(tester);
      await reach(tester, find.text('Rosa Mendoza'));
      team.failure = const SettingsFailure(SettingsFailureReason.pinTaken);

      await tester.enterText(
        find.widgetWithText(TextField, 'PIN nuevo'),
        '2580',
      );
      await tester.pump();
      await reach(tester, find.widgetWithText(OutlinedButton, 'Guardar PIN'));

      expect(
        find.text('Ese PIN ya lo tiene otra persona. Elige otro.'),
        findsOneWidget,
      );
      expect(team.pins, isEmpty);

      // Volver a la lista con «Equipo».
      await reach(tester, find.widgetWithText(TextButton, 'Equipo'));
      expect(find.text('QUIÉN TRABAJA AQUÍ'), findsOneWidget);
    });

    // Sin ficha clínica tampoco hay fotos: así llegan los módulos del servidor.
    Future<void> openDocuments(
      WidgetTester tester, {
      bool clinicalRecord = true,
      bool? clinicalPhotos,
    }) async {
      await pumpSettings(
        tester,
        clinicalRecord: clinicalRecord,
        clinicalPhotos: clinicalPhotos ?? clinicalRecord,
      );
      await tester.tap(find.text('Documentos'));
      await tester.pumpAndSettle();
    }

    testWidgets(
      'los documentos se ordenan por para qué sirven, y cada uno dice en qué está',
      (tester) async {
        await openDocuments(tester);
        expect(find.text('LO QUE ACEPTA CADA CLIENTA'), findsOneWidget);
        expect(find.text('CONSENTIMIENTOS'), findsOneWidget);
        // La política está en uso; los otros tres textos no los tiene.
        expect(find.text('En uso · versión 2'), findsOneWidget);
        expect(find.text('Publicada el 12 nov 2026'), findsOneWidget);
        expect(
          find.text('No tienes. Sin él no se le pregunta.'),
          findsNWidgets(3),
        );
        // Un consentimiento tiene texto nuevo en la biblioteca; el otro aún no se ha
        // publicado.
        expect(find.text('Texto nuevo de la plataforma'), findsOneWidget);
        expect(find.text('Sin publicar'), findsOneWidget);
        expect(
          find.text('Aún no se puede pedir en un servicio'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'sin ficha clínica hay consentimientos, pero no cuestionarios',
      (tester) async {
        await openDocuments(tester, clinicalRecord: false);
        expect(find.text('LO QUE ACEPTA CADA CLIENTA'), findsOneWidget);
        expect(find.text('CONSENTIMIENTOS'), findsOneWidget);
        expect(find.text('PREGUNTAS DE CADA TRATAMIENTO'), findsNothing);
        expect(find.text('CUESTIONARIO DE SALUD'), findsNothing);
      },
    );

    testWidgets(
      'un centro que hace fotos tiene su autorización entre los textos',
      (tester) async {
        await openDocuments(tester);
        expect(find.text('Fotos clínicas'), findsOneWidget);
        expect(find.text('Fotos en publicidad'), findsOneWidget);
      },
    );

    testWidgets(
      'con ficha clínica pero sin fotos, la autorización de las fotos clínicas no sale',
      (tester) async {
        await openDocuments(tester, clinicalPhotos: false);
        expect(find.text('Fotos clínicas'), findsNothing);
        // Su imagen en publicidad es otra cosa, y sigue; y lo de la ficha, también.
        expect(find.text('Fotos en publicidad'), findsOneWidget);
        expect(find.text('CUESTIONARIO DE SALUD'), findsOneWidget);
      },
    );

    testWidgets(
      'las preguntas de cada tratamiento y el cuestionario de salud van aparte',
      (tester) async {
        await openDocuments(tester);
        expect(find.text('PREGUNTAS DE CADA TRATAMIENTO'), findsOneWidget);
        expect(find.text('CUESTIONARIO DE SALUD'), findsOneWidget);
        // El de salud es uno: no se añaden más. Preguntas de tratamiento, las que hagan falta.
        expect(find.text('Añadir preguntas de un tratamiento'), findsOneWidget);
      },
    );

    testWidgets(
      'lo que nunca se publicó se descarta, y vuelve a la biblioteca si venía de ella',
      (tester) async {
        await openDocuments(tester);
        await reach(tester, find.text('Añadir preguntas de un tratamiento'));
        await reach(tester, find.text('Usar este'));
        final copied = documents.all.last;
        expect(copied.name, 'Preguntas de láser');

        // Lo que se ha publicado no se ofrece descartar; esto, nunca publicado, sí.
        expect(find.text('Dejar de usarlo'), findsNothing);
        await reach(tester, find.text('Descartar'));
        expect(
          find.text('Se borra del todo y no se puede deshacer.'),
          findsOneWidget,
        );
        // Pensándolo mejor, no.
        await reach(tester, find.text('Cancelar'));
        expect(documents.all, contains(copied));

        await reach(tester, find.text('Descartar'));
        await reach(tester, find.text('Sí, descartar'));
        expect(documents.all, isNot(contains(copied)));
        // De vuelta en la lista, y en la biblioteca otra vez.
        expect(find.text('PREGUNTAS DE CADA TRATAMIENTO'), findsOneWidget);
        await reach(tester, find.text('Añadir preguntas de un tratamiento'));
        expect(find.text('Preguntas de láser'), findsOneWidget);
      },
    );

    testWidgets(
      'si mientras tanto se publicó, no se descarta y se dice por qué',
      (tester) async {
        await openDocuments(tester);
        // El borrador de Microblading: política y láser están antes.
        await reach(tester, find.widgetWithText(TextButton, 'Abrir').at(2));
        documents.failure = const SettingsFailure(
          SettingsFailureReason.templatePublished,
        );

        await reach(tester, find.text('Descartar'));
        await reach(tester, find.text('Sí, descartar'));

        expect(documents.byId('t3').name, 'Microblading');
        expect(
          find.textContaining(
            'Ya se ha publicado, así que no se puede descartar',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'lo que ya no se usa queda plegado al final, y se despliega al tocarlo',
      (tester) async {
        await openDocuments(tester);
        documents.needed.clear();
        // Depilación láser, publicado: se deja de usar y se vuelve a la lista.
        await reach(tester, find.widgetWithText(TextButton, 'Abrir').at(1));
        await reach(tester, find.text('Dejar de usarlo'));
        await reach(tester, find.byIcon(Icons.chevron_left));

        expect(find.text('1 que ya no se usa'), findsOneWidget);
        expect(find.text('Depilación láser'), findsNothing);
        // Lo que se usa sigue a la vista.
        expect(find.text('Microblading'), findsOneWidget);

        await reach(tester, find.text('1 que ya no se usa'));
        expect(find.text('Depilación láser'), findsOneWidget);
        expect(find.text('Retirado'), findsOneWidget);
      },
    );

    testWidgets(
      'un texto se cambia en un borrador y se publica confirmando que está validado',
      (tester) async {
        await openDocuments(tester);
        await reach(tester, find.widgetWithText(TextButton, 'Abrir').first);
        final save = find.widgetWithText(FilledButton, 'Guardar borrador');
        final publish = find.widgetWithText(FilledButton, 'Publicar');

        // Lo que está en uso se lee con el nombre de cada campo en su sitio.
        expect(find.text('EN USO'), findsOneWidget);
        expect(find.textContaining('Versión 2, publicada el'), findsOneWidget);
        expect(
          find.textContaining(
            'Tratamos sus datos en Nombre del centro.',
            findRichText: true,
          ),
          findsOneWidget,
        );
        // Lo que se acepta al registrarse no sabe de servicios ni de profesionales.
        expect(find.text('Nombre de la clienta'), findsOneWidget);
        expect(find.text('Servicio'), findsNothing);
        // Sin cambios no hay nada que guardar ni que publicar.
        expect(tester.widget<FilledButton>(save).onPressed, isNull);
        expect(tester.widget<FilledButton>(publish).onPressed, isNull);

        await tester.enterText(
          find.widgetWithText(TextField, 'Texto'),
          'Texto nuevo. ',
        );
        // Un campo se pone con un toque, donde está el cursor.
        await reach(tester, find.text('Fecha'));
        await reach(tester, save);
        expect(
          documents.byId('t1').draft!.content.body,
          'Texto nuevo. {{date}}',
        );
        expect(documents.byId('t1').draft!.number, 3);
        // Lo que lee la clienta no ha cambiado.
        expect(documents.byId('t1').current!.number, 2);
        expect(find.text('Borrador guardado'), findsOneWidget);

        // Para publicar hay que confirmar que está validado.
        expect(tester.widget<FilledButton>(publish).onPressed, isNull);
        await reach(tester, find.byType(Checkbox));
        await reach(tester, publish);
        expect(documents.byId('t1').current!.number, 3);
        expect(
          documents.byId('t1').current!.content.body,
          'Texto nuevo. {{date}}',
        );
        expect(documents.byId('t1').draft, isNull);
        expect(
          find.text('Publicado: es el que se enseña desde ahora.'),
          findsOneWidget,
        );

        await reach(tester, find.widgetWithText(TextButton, 'Documentos'));
        expect(find.text('En uso · versión 3'), findsOneWidget);
      },
    );

    testWidgets(
      'publicar publica lo que se está viendo, aunque no se haya guardado',
      (tester) async {
        await openDocuments(tester);
        await reach(tester, find.widgetWithText(TextButton, 'Abrir').first);
        await tester.enterText(
          find.widgetWithText(TextField, 'Texto'),
          'Directo.',
        );
        await reach(tester, find.byType(Checkbox));
        await reach(tester, find.widgetWithText(FilledButton, 'Publicar'));
        expect(documents.byId('t1').current!.content.body, 'Directo.');
        expect(documents.byId('t1').current!.number, 3);
      },
    );

    testWidgets('un documento se añade partiendo de la biblioteca o en blanco', (
      tester,
    ) async {
      await openDocuments(tester);

      // Consentimientos: la biblioteca ofrece lo que el centro no ha copiado ya.
      await reach(tester, find.text('Añadir un consentimiento'));
      expect(find.text('DE QUÉ PARTIR'), findsOneWidget);
      expect(find.text('Peeling químico'), findsOneWidget);
      expect(find.text('Depilación láser'), findsNothing);
      await reach(tester, find.text('Usar este'));
      // Nace como borrador, con el texto de la biblioteca, y se abre su ficha: el nombre
      // sale en el título y en su campo.
      expect(find.text('Peeling químico'), findsNWidgets(2));
      expect(find.text('EN USO'), findsNothing);
      expect(documents.all.last.name, 'Peeling químico');
      expect(documents.all.last.current, isNull);
      expect(
        documents.all.last.draft!.content.body,
        FakeDocumentsGateway.libraryBody,
      );
      expect(
        tester
            .widget<TextField>(find.widgetWithText(TextField, 'Texto'))
            .controller!
            .text,
        FakeDocumentsGateway.libraryBody,
      );
      await reach(tester, find.widgetWithText(TextButton, 'Documentos'));

      // A la biblioteca ya no le queda ninguno que ofrecer: se va directo al blanco. Hasta
      // que no tiene nombre y texto no se puede guardar.
      await reach(tester, find.text('Añadir un consentimiento'));
      expect(find.text('DE QUÉ PARTIR'), findsNothing);
      expect(find.text('Consentimiento nuevo'), findsOneWidget);
      final save = find.widgetWithText(FilledButton, 'Guardar borrador');
      await tester.enterText(
        find.widgetWithText(TextField, 'Texto'),
        'Acepto.',
      );
      await tester.pump();
      expect(tester.widget<FilledButton>(save).onPressed, isNull);
      await tester.enterText(
        find.widgetWithText(TextField, 'Nombre del documento'),
        'Cejas',
      );
      await reach(tester, save);
      expect(documents.all.last.name, 'Cejas');
      expect(documents.all.last.kind, TemplateKind.consent);
      expect(documents.all.last.draft!.content.body, 'Acepto.');
      // Ya guardado, la ficha es la suya: se puede publicar.
      expect(find.widgetWithText(FilledButton, 'Publicar'), findsOneWidget);
      await reach(tester, find.widgetWithText(TextButton, 'Documentos'));

      // De lo que el centro tiene uno solo no se pide nombre; sin textos en la
      // biblioteca se va directo al blanco.
      await reach(tester, find.widgetWithText(TextButton, 'Añadir').first);
      expect(find.text('Fotos clínicas'), findsOneWidget);
      expect(find.text('Nombre del documento'), findsNothing);
      await tester.enterText(
        find.widgetWithText(TextField, 'Texto'),
        'Autorizo las fotos.',
      );
      await reach(
        tester,
        find.widgetWithText(FilledButton, 'Guardar borrador'),
      );
      expect(documents.all.last.kind, TemplateKind.photoAuthorization);
      expect(documents.all.last.name, 'Fotos clínicas');
      await reach(tester, find.widgetWithText(TextButton, 'Documentos'));

      // Aunque la biblioteca tenga uno, se puede empezar en blanco.
      await reach(tester, find.widgetWithText(TextButton, 'Añadir').first);
      expect(find.text('Comunicaciones comerciales'), findsNWidgets(2));
      await reach(tester, find.text('Empezar en blanco'));
      expect(find.text('DE QUÉ PARTIR'), findsNothing);
      expect(
        tester
            .widget<TextField>(find.widgetWithText(TextField, 'Texto'))
            .controller!
            .text,
        isEmpty,
      );
    });

    testWidgets(
      'el texto nuevo de la plataforma se trae como borrador, y lo que un servicio pide no se deja de usar',
      (tester) async {
        await openDocuments(tester);
        await reach(tester, find.widgetWithText(TextButton, 'Abrir').at(1));
        expect(find.text('Depilación láser'), findsNWidgets(2));

        await reach(tester, find.text('Traer el texto nuevo'));
        expect(
          documents.byId('t2').draft!.content.body,
          FakeDocumentsGateway.libraryBody,
        );
        // Lo que está en uso sigue igual hasta que se publique.
        expect(documents.byId('t2').current!.number, 1);
        expect(find.text('Traer el texto nuevo'), findsNothing);
        expect(
          tester
              .widget<TextField>(find.widgetWithText(TextField, 'Texto'))
              .controller!
              .text,
          FakeDocumentsGateway.libraryBody,
        );

        await reach(tester, find.text('Dejar de usarlo'));
        expect(documents.byId('t2').active, isTrue);
        expect(
          find.textContaining('Hay servicios que lo piden'),
          findsOneWidget,
        );

        documents.needed.clear();
        await reach(tester, find.text('Dejar de usarlo'));
        expect(documents.byId('t2').active, isFalse);
        expect(find.text('Volver a usarlo'), findsOneWidget);

        await tester.enterText(
          find.widgetWithText(TextField, 'Nombre del documento'),
          'Láser diodo',
        );
        // El «Guardar» del nombre: el de arriba es el de cada cuánto se firma.
        await reach(
          tester,
          find.widgetWithText(OutlinedButton, 'Guardar').last,
        );
        expect(documents.byId('t2').name, 'Láser diodo');
      },
    );

    testWidgets(
      'un consentimiento dice cada cuánto se firma: en cada cita, o una vez y vale unos meses',
      (tester) async {
        await openDocuments(tester);
        // En la lista, el que está en uso dice su regla; lo que no es un consentimiento, no.
        expect(find.textContaining('En cada cita'), findsOneWidget);
        await reach(tester, find.widgetWithText(TextButton, 'Abrir').at(1));
        expect(find.text('CADA CUÁNTO SE FIRMA'), findsOneWidget);

        OutlinedButton save() => tester.widget<OutlinedButton>(
          find.widgetWithText(OutlinedButton, 'Guardar').first,
        );
        // Como está no hay nada que guardar; y «vale un tiempo» sin decir cuánto, tampoco.
        expect(save().onPressed, isNull);
        await reach(tester, find.text('Una vez, y vale un tiempo'));
        expect(save().onPressed, isNull);
        await tester.enterText(find.widgetWithText(TextField, 'Meses'), '0');
        await tester.pumpAndSettle();
        expect(save().onPressed, isNull);

        await tester.enterText(find.widgetWithText(TextField, 'Meses'), '12');
        await tester.pumpAndSettle();
        await reach(
          tester,
          find.widgetWithText(OutlinedButton, 'Guardar').first,
        );
        expect(documents.byId('t2').consentValidityMonths, 12);
        expect(find.text('Guardado'), findsOneWidget);
        // No es parte del texto: no deja nada por publicar.
        expect(documents.byId('t2').draft, isNull);

        // Y se vuelve a pedir en cada cita.
        await reach(tester, find.text('En cada cita'));
        await reach(
          tester,
          find.widgetWithText(OutlinedButton, 'Guardar').first,
        );
        expect(documents.byId('t2').consentValidityMonths, isNull);
      },
    );

    testWidgets('solo un consentimiento dice cada cuánto se firma', (
      tester,
    ) async {
      await openDocuments(tester);
      // La política de privacidad se acepta una vez; no lleva esa regla.
      await reach(tester, find.widgetWithText(TextButton, 'Abrir').first);
      expect(find.text('CADA CUÁNTO SE FIRMA'), findsNothing);
    });

    testWidgets(
      'los cambios guardados de un texto ya publicado se pueden descartar',
      (tester) async {
        await openDocuments(tester);
        // La política de privacidad es el primero que se puede abrir, y está publicada.
        await reach(tester, find.widgetWithText(TextButton, 'Abrir').first);
        final inUse = documents.byId('t1').current!.content.body;
        // Sin cambios guardados no hay nada que descartar.
        expect(find.text('Descartar los cambios'), findsNothing);

        await tester.enterText(
          find.widgetWithText(TextField, 'Texto'),
          'Otro texto que al final no se quiere.',
        );
        await reach(
          tester,
          find.widgetWithText(FilledButton, 'Guardar borrador'),
        );
        expect(documents.byId('t1').draft, isNotNull);

        // Se pregunta antes: lo guardado se pierde.
        await reach(tester, find.text('Descartar los cambios'));
        expect(documents.byId('t1').draft, isNotNull);
        await reach(tester, find.text('Sí, descartar'));

        expect(documents.byId('t1').draft, isNull);
        // Lo que está en uso no ha cambiado, y es lo que se vuelve a ver.
        expect(documents.byId('t1').current!.content.body, inUse);
        expect(
          tester
              .widget<TextField>(find.widgetWithText(TextField, 'Texto'))
              .controller!
              .text,
          inUse,
        );
        expect(find.text('Descartar los cambios'), findsNothing);
      },
    );

    testWidgets('un cuestionario se cambia pregunta a pregunta', (
      tester,
    ) async {
      await openDocuments(tester);
      expect(find.text('CUESTIONARIO DE SALUD'), findsOneWidget);
      // El de salud es el cuarto que se puede abrir: política, dos consentimientos y él.
      await reach(tester, find.widgetWithText(TextButton, 'Abrir').at(3));
      final save = find.widgetWithText(FilledButton, 'Guardar borrador');
      List<TemplateQuestion> drafted() =>
          documents.byId('t4').draft!.content.questions;

      // Cada pregunta se lee en dos líneas, en lo que está en uso y en el borrador.
      expect(find.text('1. ¿Está embarazada?'), findsNWidgets(2));
      expect(
        find.text('Sí o no · Obligatoria · Avisa si responde: Sí'),
        findsNWidgets(2),
      );
      expect(find.text('Texto libre'), findsNWidgets(2));
      // Un cuestionario no lleva campos que se rellenan solos.
      expect(find.text('Nombre de la clienta'), findsNothing);

      // Una nueva se abre para escribirla; a medias no se puede guardar.
      await reach(tester, find.text('Añadir una pregunta'));
      expect(tester.widget<FilledButton>(save).onPressed, isNull);
      await tester.enterText(
        find.widgetWithText(TextField, 'Pregunta 3'),
        '¿Cómo reacciona su piel al sol? ',
      );
      await reach(
        tester,
        find.widgetWithText(OptionButton, 'Elegir una opción'),
      );
      // De elegir, necesita al menos dos opciones escritas.
      expect(tester.widget<FilledButton>(save).onPressed, isNull);
      await tester.enterText(
        find.widgetWithText(TextField, 'Opción 1'),
        'Se quema',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Opción 2'),
        'No se quema',
      );
      await reach(tester, find.text('Añadir opción'));
      await tester.enterText(
        find.widgetWithText(TextField, 'Opción 3'),
        'A veces',
      );
      await reach(tester, find.widgetWithText(OptionButton, 'Se quema'));
      // La primera casilla es la de la pregunta; la otra, la de publicar.
      await reach(tester, find.byType(Checkbox).first);
      await reach(tester, find.text('Listo'));
      expect(find.text('3. ¿Cómo reacciona su piel al sol?'), findsOneWidget);
      expect(
        find.text(
          'Elegir una opción: Se quema, No se quema, A veces · Obligatoria · '
          'Avisa si responde: Se quema',
        ),
        findsOneWidget,
      );

      // Sube un puesto y se guarda.
      await reach(tester, find.byTooltip('Subir').last);
      await reach(tester, save);
      expect(drafted().map((question) => question.text), [
        '¿Está embarazada?',
        '¿Cómo reacciona su piel al sol?',
        '¿Tiene alguna alergia?',
      ]);
      final added = drafted()[1];
      expect(added.kind, AnswerKind.choice);
      expect(added.options, ['Se quema', 'No se quema', 'A veces']);
      expect(added.alertOn, ['Se quema']);
      expect(added.required, isTrue);
      // Su identificador es nuevo: no hereda las respuestas de ninguna otra.
      expect(added.id, isNot(anyOf('pregnancy', 'allergies')));
      // Las que ya estaban conservan el suyo.
      expect(drafted().first.id, 'pregnancy');
      // Lo que responde la clienta no ha cambiado.
      expect(documents.byId('t4').current!.content.questions.length, 2);

      // Quitar una y arrepentirse: se vuelve a lo guardado.
      await reach(tester, find.widgetWithText(TextButton, 'Quitar').first);
      expect(find.text('1. ¿Cómo reacciona su piel al sol?'), findsOneWidget);
      await reach(tester, find.text('Deshacer cambios'));
      expect(find.text('2. ¿Cómo reacciona su piel al sol?'), findsOneWidget);

      await reach(tester, find.byType(Checkbox));
      await reach(tester, find.widgetWithText(FilledButton, 'Publicar'));
      expect(documents.byId('t4').current!.number, 2);
      expect(documents.byId('t4').current!.content.questions.length, 3);
      expect(
        documents.byId('t4').current!.content.body,
        'Sus respuestas nos ayudan.',
      );
    });

    testWidgets(
      'las preguntas de un tratamiento se añaden en blanco o de la biblioteca',
      (tester) async {
        await openDocuments(tester);
        await reach(tester, find.text('Añadir preguntas de un tratamiento'));
        expect(find.text('Preguntas de láser'), findsOneWidget);
        await reach(tester, find.text('Empezar en blanco'));
        expect(find.text('Preguntas de un tratamiento'), findsOneWidget);
        final save = find.widgetWithText(FilledButton, 'Guardar borrador');

        await tester.enterText(
          find.widgetWithText(TextField, 'Nombre del documento'),
          'Preguntas de peeling',
        );
        await tester.pump();
        // Sin preguntas no es un cuestionario.
        expect(tester.widget<FilledButton>(save).onPressed, isNull);
        await reach(tester, find.text('Añadir una pregunta'));
        await tester.enterText(
          find.widgetWithText(TextField, 'Pregunta 1'),
          '¿Usa retinol?',
        );
        await reach(tester, find.widgetWithText(OptionButton, 'Sí'));
        await reach(tester, save);

        final created = documents.all.last;
        expect(created.kind, TemplateKind.treatmentQuestions);
        expect(created.name, 'Preguntas de peeling');
        expect(created.draft!.content.body, isEmpty);
        final question = created.draft!.content.questions.single;
        expect(question.text, '¿Usa retinol?');
        expect(question.kind, AnswerKind.yesNo);
        expect(question.alertOn, [TemplateQuestion.yes]);
        expect(question.required, isFalse);
        await reach(tester, find.widgetWithText(TextButton, 'Documentos'));

        // De la biblioteca, con sus preguntas.
        await reach(tester, find.text('Añadir preguntas de un tratamiento'));
        await reach(tester, find.text('Usar este'));
        expect(find.text('1. ¿Ha tomado el sol?'), findsOneWidget);
        expect(
          documents.all.last.draft!.content.questions,
          FakeDocumentsGateway.libraryQuestions,
        );
      },
    );

    testWidgets('una plantilla de notas dice qué se apunta, campo a campo', (
      tester,
    ) async {
      await openDocuments(tester);
      expect(find.text('NOTAS DE SESIÓN'), findsOneWidget);
      expect(find.text('Fototipo · Zona · Potencia'), findsOneWidget);
      // La quinta que se puede abrir: política, dos consentimientos, cuestionario y ella.
      await reach(tester, find.widgetWithText(TextButton, 'Abrir').at(4));
      final save = find.widgetWithText(FilledButton, 'Guardar');
      List<NoteField> saved() => notes.all.single.data.fields;

      expect(find.text('1. Fototipo'), findsOneWidget);
      expect(
        find.text('Elegir de una lista: I, II, III · Obligatorio'),
        findsOneWidget,
      );
      expect(tester.widget<FilledButton>(save).onPressed, isNull);

      // Uno nuevo se abre para escribirlo; sin nombre no se puede guardar.
      await reach(tester, find.text('Añadir un campo'));
      await tester.pump();
      expect(tester.widget<FilledButton>(save).onPressed, isNull);
      await tester.enterText(
        find.widgetWithText(TextField, 'Campo 4'),
        'Gel conductor',
      );
      await reach(tester, find.widgetWithText(OptionButton, 'Producto y lote'));
      await reach(tester, find.text('Listo'));
      expect(find.text('4. Gel conductor'), findsOneWidget);

      // Dos campos no pueden llamarse igual.
      await reach(tester, find.widgetWithText(TextButton, 'Cambiar').at(2));
      await tester.enterText(find.widgetWithText(TextField, 'Campo 3'), 'zona');
      await tester.pump();
      expect(find.text('Dos campos se llaman igual.'), findsOneWidget);
      expect(tester.widget<FilledButton>(save).onPressed, isNull);
      await tester.enterText(
        find.widgetWithText(TextField, 'Campo 3'),
        'Potencia, en J/cm²',
      );
      await reach(tester, find.text('Listo'));
      expect(find.text('Dos campos se llaman igual.'), findsNothing);

      // El último sube un puesto, y se guarda.
      await reach(tester, find.byTooltip('Subir').last);
      await reach(tester, save);
      expect(saved().map((field) => field.label), [
        'Fototipo',
        'Zona',
        'Gel conductor',
        'Potencia, en J/cm²',
      ]);
      expect(saved()[2].kind, NoteFieldKind.productLot);
      expect(saved()[0].options, ['I', 'II', 'III']);
      expect(find.text('Guardado'), findsOneWidget);

      // Mientras un servicio la tenga no se deja de usar.
      await reach(tester, find.text('Dejar de usarla'));
      expect(notes.all.single.active, isTrue);
      expect(find.textContaining('Hay servicios que lo piden'), findsOneWidget);
      notes.needed.clear();
      await reach(tester, find.text('Dejar de usarla'));
      expect(notes.all.single.active, isFalse);
      expect(find.text('Volver a usarla'), findsOneWidget);
    });

    testWidgets(
      'una plantilla de notas nueva necesita nombre y campos completos',
      (tester) async {
        await openDocuments(tester);
        await reach(tester, find.text('Añadir una plantilla de notas'));
        expect(find.text('Plantilla de notas nueva'), findsOneWidget);
        final save = find.widgetWithText(FilledButton, 'Guardar');

        await tester.enterText(
          find.widgetWithText(TextField, 'Nombre de la plantilla'),
          'Fórmula de color',
        );
        await tester.pump();
        // Sin campos no hay nada que apuntar.
        expect(tester.widget<FilledButton>(save).onPressed, isNull);
        await reach(tester, find.text('Añadir un campo'));
        await tester.enterText(
          find.widgetWithText(TextField, 'Campo 1'),
          'Tinte',
        );
        // De lista: hasta que sus opciones no están escritas no vale.
        await reach(
          tester,
          find.widgetWithText(OptionButton, 'Elegir de una lista'),
        );
        expect(tester.widget<FilledButton>(save).onPressed, isNull);
        await tester.enterText(
          find.widgetWithText(TextField, 'Opción 1'),
          'Rubio ceniza',
        );
        // La que sobra se quita: con una basta.
        await reach(tester, find.widgetWithText(TextButton, 'Quitar').last);
        await reach(tester, save);

        final created = notes.all.last;
        expect(created.data.name, 'Fórmula de color');
        expect(created.active, isTrue);
        expect(created.data.fields.single.label, 'Tinte');
        expect(created.data.fields.single.kind, NoteFieldKind.select);
        expect(created.data.fields.single.options, ['Rubio ceniza']);
        // Ya guardada, se puede dejar de usar.
        expect(find.text('Dejar de usarla'), findsOneWidget);
      },
    );

    Future<void> openBookingRules(
      WidgetTester tester, {
      bool clinicalRecord = true,
    }) async {
      await pumpSettings(tester, clinicalRecord: clinicalRecord);
      await tester.tap(find.text('Citas y reservas'));
      await tester.pumpAndSettle();
    }

    testWidgets(
      'los motivos para saltarse un paso: los de cualquiera, a mano',
      (tester) async {
        await openBookingRules(tester);
        await tester.ensureVisible(
          find.text('CUANDO UN PASO DE LA CITA NO SE HACE'),
        );
        expect(find.text('Para cualquier paso'), findsOneWidget);
        expect(find.text('La clienta tenía prisa'), findsOneWidget);

        // Los habituales se añaden con un toque, y el que ya está deja de ofrecerse.
        await reach(tester, find.bySemanticsLabel('Añadir «No dio tiempo»'));
        expect(skips.all.last.step, SkipStep.any);
        expect(skips.all.last.description, 'No dio tiempo');
        expect(find.bySemanticsLabel('Añadir «No dio tiempo»'), findsNothing);
        expect(
          find.bySemanticsLabel('Añadir «No hacía falta esta vez»'),
          findsOneWidget,
        );

        // Los de un paso concreto: como hay alguno, se ven abiertos en el primero que tiene.
        expect(find.text('1 motivo propio de un paso'), findsOneWidget);
        expect(find.text('Lo contestó en su visita anterior'), findsOneWidget);
        expect(
          find.widgetWithText(OptionButton, 'Cuestionario de salud · 1'),
          findsOneWidget,
        );

        // Uno nuevo va al paso que se está viendo.
        final newReason = find.widgetWithText(TextField, 'Motivo nuevo').last;
        await tester.enterText(newReason, 'Lo trae de otro centro');
        await reach(tester, find.widgetWithText(OutlinedButton, 'Añadir').last);
        expect(skips.all.last.step, SkipStep.healthQuestionnaire);
        expect(skips.all.last.description, 'Lo trae de otro centro');
        expect(
          find.widgetWithText(OptionButton, 'Cuestionario de salud · 2'),
          findsOneWidget,
        );
        // En un paso no se repite.
        await tester.enterText(newReason, 'Lo contestó en su visita anterior');
        await reach(tester, find.widgetWithText(OutlinedButton, 'Añadir').last);
        expect(
          find.text('Ese paso ya tiene un motivo con ese nombre.'),
          findsOneWidget,
        );

        // Se pliegan.
        await reach(tester, find.text('Solo para un paso concreto'));
        expect(find.text('Lo contestó en su visita anterior'), findsNothing);
        expect(find.text('La clienta tenía prisa'), findsOneWidget);
      },
    );

    testWidgets('sin ficha clínica solo se saltan los pasos que hay', (
      tester,
    ) async {
      // Ya no está en Documentos.
      await openDocuments(tester, clinicalRecord: false);
      expect(find.text('NOTAS DE SESIÓN'), findsNothing);
      expect(find.text('CUANDO UN PASO DE LA CITA NO SE HACE'), findsNothing);

      await tester.tap(find.text('Citas y reservas'));
      await tester.pumpAndSettle();
      // Los de los pasos que no hay no cuentan: se ve plegado.
      expect(find.text('Lo contestó en su visita anterior'), findsNothing);
      await reach(tester, find.text('Solo para un paso concreto'));
      expect(
        find.widgetWithText(OptionButton, 'Datos de registro'),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(OptionButton, 'Política de privacidad'),
        findsOneWidget,
      );
      expect(find.textContaining('Cuestionario de salud'), findsNothing);
      expect(find.text('Fotos de antes'), findsNothing);
      expect(find.widgetWithText(OptionButton, 'Fotos clínicas'), findsNothing);
    });

    testWidgets(
      'con ficha clínica pero sin fotos, de las fotos no hay nada que saltarse',
      (tester) async {
        await pumpSettings(tester, clinicalPhotos: false);
        await tester.tap(find.text('Citas y reservas'));
        await tester.pumpAndSettle();
        // Hay un motivo del cuestionario: lo de cada paso se ve desplegado.
        await tester.ensureVisible(
          find.text('Lo contestó en su visita anterior'),
        );
        // El paso que tiene motivos lleva su cuenta.
        expect(
          find.widgetWithText(OptionButton, 'Cuestionario de salud · 1'),
          findsOneWidget,
        );
        expect(
          find.widgetWithText(OptionButton, 'Notas de sesión'),
          findsOneWidget,
        );
        expect(
          find.widgetWithText(OptionButton, 'Fotos de antes'),
          findsNothing,
        );
        expect(
          find.widgetWithText(OptionButton, 'Fotos de después'),
          findsNothing,
        );
        expect(
          find.widgetWithText(OptionButton, 'Fotos clínicas'),
          findsNothing,
        );
      },
    );

    testWidgets('las reglas de reserva y de faltas se guardan juntas', (
      tester,
    ) async {
      await openBookingRules(tester);
      expect(find.text('RESERVAS Y FALTAS'), findsOneWidget);
      final save = find.widgetWithText(FilledButton, 'Guardar').first;
      Finder option(String label) => find.widgetWithText(OptionButton, label);
      Finder field(String label) => find.widgetWithText(TextField, label);
      expect(tester.widget<OptionButton>(option('15 min')).selected, isTrue);
      expect(tester.widget<FilledButton>(save).onPressed, isNull);

      await reach(tester, option('30 min'));
      await tester.enterText(field('Horas de antelación'), '12');
      // Sin horas que guardar el hueco no vale.
      await tester.enterText(field('Horas que se guarda'), '');
      await tester.pump();
      expect(tester.widget<FilledButton>(save).onPressed, isNull);
      await tester.enterText(field('Horas que se guarda'), '72');

      // La regla por faltas solo pide sus datos si se enciende, y entonces todos.
      expect(field('Con cuántas'), findsNothing);
      await reach(tester, find.byType(Switch).first);
      expect(field('Con cuántas'), findsOneWidget);
      expect(
        find.textContaining('Para encenderla hace falta decir'),
        findsOneWidget,
      );
      expect(tester.widget<FilledButton>(save).onPressed, isNull);
      await tester.enterText(field('Con cuántas'), '2');
      await tester.enterText(field('En los últimos meses'), '6');
      await reach(tester, option('Un porcentaje'));
      // Un porcentaje no pasa de cien.
      await tester.enterText(field('Porcentaje de la cita'), '150');
      await tester.pump();
      expect(tester.widget<FilledButton>(save).onPressed, isNull);
      await tester.enterText(field('Porcentaje de la cita'), '50');
      await tester.pump();
      expect(
        find.textContaining('Para encenderla hace falta decir'),
        findsNothing,
      );

      // Los recordatorios salen a otra hora.
      pickedTime = 18 * 60 + 30;
      await reach(tester, find.widgetWithText(OutlinedButton, 'A las'));
      await reach(tester, save);

      expect(
        centerRules.rules,
        const BookingRules(
          slotMinutes: 30,
          lateCancellationHours: 12,
          depositHoldHours: 72,
          noShowEnabled: true,
          noShow: NoShowRule(
            count: 2,
            months: 6,
            kind: NoShowDepositKind.percent,
            value: 50,
          ),
          remindersEnabled: true,
          reminderMinute: 18 * 60 + 30,
        ),
      );
      expect(find.text('Guardado'), findsOneWidget);

      // Apagar los recordatorios esconde su hora.
      await reach(tester, find.byType(Switch).last);
      expect(find.widgetWithText(OutlinedButton, 'A las'), findsNothing);
      await reach(tester, save);
      expect(centerRules.rules.remindersEnabled, isFalse);
      // Lo demás no se ha movido.
      expect(centerRules.rules.noShowEnabled, isTrue);
      expect(centerRules.rules.slotMinutes, 30);
    });

    testWidgets('la vigencia del cuestionario es de la ficha clínica', (
      tester,
    ) async {
      await openBookingRules(tester);
      expect(find.text('CUESTIONARIO DE SALUD'), findsOneWidget);
      final save = find.widgetWithText(FilledButton, 'Guardar').last;
      expect(tester.widget<FilledButton>(save).onPressed, isNull);
      // Entre 1 y 120 meses.
      await tester.enterText(
        find.widgetWithText(TextField, 'Meses que vale'),
        '0',
      );
      await tester.pump();
      expect(tester.widget<FilledButton>(save).onPressed, isNull);
      await tester.enterText(
        find.widgetWithText(TextField, 'Meses que vale'),
        '24',
      );
      await reach(tester, save);
      expect(centerRules.months, 24);
    });

    Future<void> openMessages(WidgetTester tester) async {
      await pumpSettings(tester);
      await tester.tap(find.text('Mensajes'));
      await tester.pumpAndSettle();
    }

    /// Abre la ficha del mensaje que ocupa ese lugar en la lista: el recordatorio por
    /// correo (0) y por WhatsApp (1), el cambio de cita por correo (2) y por WhatsApp (3),
    /// el comprobante (4) y el documento firmado (5).
    Future<void> openMessage(WidgetTester tester, int index) =>
        reach(tester, find.widgetWithText(TextButton, 'Abrir').at(index));

    testWidgets(
      'los mensajes se listan por lo que son, con cuándo sale cada uno',
      (tester) async {
        await openMessages(tester);
        expect(find.text('LO QUE RECIBE LA CLIENTA'), findsOneWidget);
        for (final name in const [
          'Recordatorio de cita',
          'Cambio de cita',
          'Comprobante de compra',
          'Documento firmado',
        ]) {
          expect(find.text(name), findsOneWidget);
        }
        // El cambio de cita sale solo por correo y, por WhatsApp, cuando recepción quiere.
        expect(
          find.text(
            'Lo envía recepción con un toque, después de cambiar una cita.',
          ),
          findsOneWidget,
        );
        // La hora del recordatorio es la de las reglas del centro.
        expect(
          find.text('Sale solo el día antes, a las 10:00.'),
          findsOneWidget,
        );
        expect(find.text('WhatsApp'), findsNWidgets(2));
        expect(find.text('Correo'), findsNWidgets(4));
        expect(find.text('Texto del centro'), findsOneWidget);
        expect(find.text('Texto propuesto'), findsNWidgets(5));
      },
    );

    testWidgets('con los recordatorios apagados, el correo dice que no sale', (
      tester,
    ) async {
      await pumpSettings(tester);
      centerRules.rules = const BookingRules(
        slotMinutes: 15,
        lateCancellationHours: 24,
        depositHoldHours: 48,
        noShowEnabled: false,
        noShow: NoShowRule(),
        remindersEnabled: false,
        reminderMinute: 10 * 60,
      );
      await tester.tap(find.text('Mensajes'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Ahora no sale'), findsOneWidget);
      // Los de WhatsApp los envía recepción: no dependen de eso.
      expect(find.textContaining('Lo envía recepción'), findsNWidgets(2));
    });

    testWidgets('el texto de un mensaje se escribe viendo cómo le llega', (
      tester,
    ) async {
      await openMessages(tester);
      await openMessage(tester, 1);
      expect(find.text('Recordatorio de cita · WhatsApp'), findsOneWidget);
      final save = find.widgetWithText(FilledButton, 'Guardar');
      final body = find.widgetWithText(TextField, 'Mensaje');
      // Un WhatsApp no lleva asunto.
      expect(find.widgetWithText(TextField, 'Asunto'), findsNothing);
      expect(tester.widget<FilledButton>(save).onPressed, isNull);
      expect(find.textContaining('Hola, Ana. Te esperamos el'), findsOneWidget);

      // El ejemplo lleva los datos del centro: lo que le falta se ve vacío, y se avisa.
      await tester.enterText(
        body,
        ' Hola, {{client.firstName}}. Te esperamos en {{ center.name }}; '
        'escríbenos al {{center.whatsapp}}. ',
      );
      await tester.pump();
      expect(
        find.text(
          'Hola, Ana. Te esperamos en Estética Lumière; escríbenos al .',
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining('Tu centro no tiene puesto el WhatsApp'),
        findsOneWidget,
      );
      expect(tester.widget<FilledButton>(save).onPressed, isNotNull);

      // Un dato que el mensaje no conoce, o uno a medio escribir, no deja guardar.
      await tester.enterText(body, 'Hola, {{cliente}}');
      await tester.pump();
      expect(
        find.textContaining('«{{cliente}}» no es un dato de este mensaje'),
        findsOneWidget,
      );
      expect(tester.widget<FilledButton>(save).onPressed, isNull);
      await tester.enterText(body, 'Hola, {{client.firstName}');
      await tester.pump();
      expect(find.textContaining('Hay unas llaves sueltas'), findsOneWidget);
      expect(tester.widget<FilledButton>(save).onPressed, isNull);

      // Un dato se pone tocándolo, donde está el cursor.
      await tester.enterText(body, 'Hola, ');
      await reach(tester, find.widgetWithText(OptionButton, 'Nombre'));
      await tester.enterText(
        body,
        '${tester.widget<TextField>(body).controller!.text}: tu cita es el ',
      );
      await reach(tester, find.widgetWithText(OptionButton, 'Fecha'));
      expect(
        tester.widget<TextField>(body).controller!.text,
        'Hola, {{client.firstName}}: tu cita es el {{date}}',
      );
      await reach(tester, save);
      expect(messages.saved, (
        MessageKind.appointmentReminder,
        MessageChannel.whatsapp,
        const MessageText(
          body: 'Hola, {{client.firstName}}: tu cita es el {{date}}',
        ),
      ));
      expect(find.text('Guardado'), findsOneWidget);
      expect(tester.widget<FilledButton>(save).onPressed, isNull);

      // Si el servidor no lo acepta, se dice.
      await tester.enterText(body, 'Hola');
      messages.failure = const SettingsFailure(SettingsFailureReason.invalid);
      await reach(tester, save);
      expect(find.text('Esos valores no valen. Revísalos.'), findsOneWidget);
    });

    testWidgets('un correo lleva asunto, y sus datos van a donde se escribe', (
      tester,
    ) async {
      await openMessages(tester);
      await openMessage(tester, 0);
      expect(find.text('Recordatorio de cita · Correo'), findsOneWidget);
      final save = find.widgetWithText(FilledButton, 'Guardar');
      final subject = find.widgetWithText(TextField, 'Asunto');
      // En el ejemplo, el asunto también va relleno.
      expect(
        find.text('Recordatorio de tu cita en Estética Lumière'),
        findsOneWidget,
      );
      // Es el texto propuesto: no hay otro al que volver.
      expect(find.text('Volver al texto propuesto'), findsNothing);

      await tester.enterText(subject, '');
      await tester.pump();
      expect(tester.widget<FilledButton>(save).onPressed, isNull);
      await tester.tap(subject);
      await tester.enterText(subject, 'Te esperamos en ');
      await reach(tester, find.widgetWithText(OptionButton, 'Centro'));
      expect(
        tester.widget<TextField>(subject).controller!.text,
        'Te esperamos en {{center.name}}',
      );
      await reach(tester, save);
      expect(messages.saved?.$2, MessageChannel.email);
      expect(messages.saved?.$3.subject, 'Te esperamos en {{center.name}}');

      // Un comprobante no es de una cita: no tiene servicios que decir.
      expect(find.widgetWithText(OptionButton, 'Servicios'), findsOneWidget);
      await reach(tester, find.widgetWithText(TextButton, 'Mensajes'));
      expect(find.text('Texto del centro'), findsNWidgets(2));
      await openMessage(tester, 4);
      expect(find.text('Comprobante de compra · Correo'), findsOneWidget);
      expect(find.widgetWithText(OptionButton, 'Servicios'), findsNothing);
      expect(find.widgetWithText(OptionButton, 'Hora'), findsOneWidget);
    });

    testWidgets('volver al texto propuesto se confirma', (tester) async {
      await openMessages(tester);
      await openMessage(tester, 1);
      final body = find.widgetWithText(TextField, 'Mensaje');
      await reach(
        tester,
        find.widgetWithText(TextButton, 'Volver al texto propuesto'),
      );
      expect(
        find.textContaining('Se borra el texto de tu centro'),
        findsOneWidget,
      );
      await reach(tester, find.widgetWithText(TextButton, 'Cancelar'));
      expect(
        find.textContaining('Se borra el texto de tu centro'),
        findsNothing,
      );
      expect(messages.messagesNow[1].custom, isTrue);

      await reach(
        tester,
        find.widgetWithText(TextButton, 'Volver al texto propuesto'),
      );
      await reach(tester, find.widgetWithText(OutlinedButton, 'Sí, volver'));
      expect(messages.messagesNow[1].custom, isFalse);
      expect(
        tester.widget<TextField>(body).controller!.text,
        FakeMessagesGateway.proposedWhatsapp,
      );
      expect(
        find.text('El mensaje vuelve a salir con el texto propuesto.'),
        findsOneWidget,
      );
      // Ya es el propuesto: no hay a qué volver.
      expect(find.text('Volver al texto propuesto'), findsNothing);
    });

    /// Abre un apartado de los últimos de la lista de Ajustes, que no se pintan hasta que
    /// se baja hasta ellos.
    Future<void> openLower(WidgetTester tester, String section) async {
      await tester.scrollUntilVisible(
        find.text(section),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await reach(tester, find.text(section));
    }

    Future<void> openDevices(WidgetTester tester) async {
      await pumpSettings(tester);
      await openLower(tester, 'Dispositivos');
    }

    testWidgets(
      'el bloqueo de la pantalla: tras cuántos minutos y al apagarse la pantalla',
      (tester) async {
        await openDevices(tester);
        expect(find.text('BLOQUEO DE LA PANTALLA'), findsOneWidget);
        OptionButton minutes(String label) => tester.widget<OptionButton>(
          find.widgetWithText(OptionButton, label),
        );
        expect(minutes('3 min').selected, isTrue);
        expect(find.widgetWithText(OptionButton, '30 min'), findsOneWidget);
        final screenOff = find.descendant(
          of: find
              .ancestor(
                of: find.text('Al apagarse la pantalla'),
                matching: find.byType(Row),
              )
              .first,
          matching: find.byType(Switch),
        );
        expect(tester.widget<Switch>(screenOff).value, isTrue);

        // Cada cambio se guarda al tocarlo, y esta tablet lo aplica ya.
        await tester.tap(find.widgetWithText(OptionButton, '10 min'));
        await tester.pumpAndSettle();
        expect(
          devices.screenLocks.single,
          const ScreenLock(minutes: 10, onScreenOff: true),
        );
        expect(minutes('10 min').selected, isTrue);
        expect(screenLockChanged, 1);

        await tester.tap(screenOff);
        await tester.pumpAndSettle();
        expect(
          devices.screenLocks.last,
          const ScreenLock(minutes: 10, onScreenOff: false),
        );
        expect(tester.widget<Switch>(screenOff).value, isFalse);
        expect(screenLockChanged, 2);
      },
    );

    testWidgets('si no se puede guardar el bloqueo, se ve lo que había', (
      tester,
    ) async {
      await openDevices(tester);
      devices.failure = const SettingsFailure(SettingsFailureReason.unexpected);

      await tester.tap(find.widgetWithText(OptionButton, '5 min'));
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<OptionButton>(find.widgetWithText(OptionButton, '3 min'))
            .selected,
        isTrue,
      );
      expect(screenLockChanged, 0);
      expect(
        find.text('No se ha podido guardar. Inténtalo de nuevo.'),
        findsOneWidget,
      );
    });

    testWidgets(
      'los dispositivos con acceso van primero, y el que se usa el primero',
      (tester) async {
        await openDevices(tester);
        expect(find.text('CON ACCESO AL CENTRO'), findsOneWidget);
        expect(find.text('YA SIN ACCESO'), findsOneWidget);
        double top(String name) => tester.getTopLeft(find.text(name)).dy;
        // El que se está usando, después el de uso más reciente, y aparte el que no entra.
        expect(
          top('Tablet de recepción'),
          lessThan(top('Ordenador del despacho')),
        );
        expect(
          top('Ordenador del despacho'),
          lessThan(top('Tablet de cabina')),
        );
        expect(top('Tablet de cabina'), lessThan(top('Tablet antigua')));
        expect(find.text('El que estás usando'), findsOneWidget);
        expect(find.textContaining('Último uso: hoy, 00:05'), findsOneWidget);
        expect(find.textContaining('Último uso: ayer, 09:00'), findsOneWidget);
        expect(
          find.textContaining('Último uso: el 8 nov 2026'),
          findsOneWidget,
        );
        expect(find.text('Tablet · Desde el 2 sept 2026'), findsOneWidget);
        // Solo se desvincula lo que tiene acceso.
        expect(
          find.widgetWithText(TextButton, 'Desvincular'),
          findsNWidgets(3),
        );
        expect(find.textContaining('Para añadir otro'), findsOneWidget);
      },
    );

    testWidgets(
      'de los que ya no entran se enseñan los últimos, y el resto se pide',
      (tester) async {
        await pumpSettings(tester);
        devices.devicesNow = [
          ...devices.devicesNow,
          for (var day = 1; day <= 7; day++)
            CenterDevice(
              id: 'viejo$day',
              name: 'Tablet vieja $day',
              kind: DeviceKind.tablet,
              linkedAt: DateTime(2026, 1, 1),
              lastUsedAt: null,
              unlinkedAt: DateTime(2026, 2, day),
              linked: false,
              current: false,
            ),
        ];
        await openLower(tester, 'Dispositivos');
        // Hay ocho sin acceso: los cinco que lo perdieron los últimos, y tres más.
        expect(find.text('Tablet antigua'), findsOneWidget);
        expect(find.text('Tablet vieja 7'), findsOneWidget);
        expect(find.text('Tablet vieja 4'), findsOneWidget);
        expect(find.text('Tablet vieja 3'), findsNothing);
        await reach(tester, find.text('Ver los 3 anteriores'));
        expect(find.text('Tablet vieja 1'), findsOneWidget);
        expect(find.textContaining('anteriores'), findsNothing);
      },
    );

    testWidgets('desvincular un dispositivo se confirma en su fila', (
      tester,
    ) async {
      await openDevices(tester);
      // El tercero con acceso es la tablet de cabina.
      await reach(tester, find.widgetWithText(TextButton, 'Desvincular').at(2));
      expect(
        find.textContaining('Pierde el acceso al instante'),
        findsOneWidget,
      );
      await reach(tester, find.widgetWithText(TextButton, 'Cancelar'));
      expect(find.textContaining('Pierde el acceso al instante'), findsNothing);
      expect(devices.unlinked, isEmpty);

      // Si el servidor no deja, se dice y sigue con acceso.
      devices.failure = const SettingsFailure(
        SettingsFailureReason.unreachable,
      );
      await reach(tester, find.widgetWithText(TextButton, 'Desvincular').at(2));
      await reach(tester, find.widgetWithText(OutlinedButton, 'Desvincular'));
      expect(devices.unlinked, isEmpty);
      expect(find.widgetWithText(TextButton, 'Desvincular'), findsNWidgets(3));

      await reach(tester, find.widgetWithText(TextButton, 'Desvincular').at(2));
      await reach(tester, find.widgetWithText(OutlinedButton, 'Desvincular'));
      expect(devices.unlinked, ['d2']);
      // Pasa a los que ya no entran.
      expect(find.widgetWithText(TextButton, 'Desvincular'), findsNWidgets(2));
      expect(find.text('Sin acceso'), findsNWidgets(2));
    });

    testWidgets(
      'desvincular el que se está usando avisa de que se cierra la sesión',
      (tester) async {
        await openDevices(tester);
        await reach(
          tester,
          find.widgetWithText(TextButton, 'Desvincular').first,
        );
        expect(find.textContaining('Es el que estás usando'), findsOneWidget);
        expect(find.textContaining('se cierra la sesión'), findsOneWidget);
        await reach(tester, find.widgetWithText(OutlinedButton, 'Desvincular'));
        expect(devices.unlinked, ['d1']);

        // El servidor ya no le deja leer la lista y la sesión se cierra: la pantalla
        // desaparece sin que nadie se quede esperando esa lista ni salte un error suelto.
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
      },
    );

    Future<void> openData(WidgetTester tester) async {
      await pumpSettings(tester);
      await openLower(tester, 'Copia de los datos');
    }

    testWidgets(
      'al cambiar de apartado con cambios sin guardar se pregunta antes',
      (tester) async {
        await pumpSettings(tester);
        await tester.tap(find.text('Datos del negocio'));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.widgetWithText(TextField, 'Nombre comercial'),
          'Lumière Estética y Spa',
        );
        await tester.pump();

        await tester.tap(find.text('Horario'));
        await tester.pumpAndSettle();
        expect(find.text('Hay cambios sin guardar'), findsOneWidget);
        await tester.tap(find.text('Seguir aquí'));
        await tester.pumpAndSettle();
        // Sigue donde estaba, con lo que había escrito.
        expect(find.text('Lumière Estética y Spa'), findsOneWidget);

        await tester.tap(find.text('Horario'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Salir sin guardar'));
        await tester.pumpAndSettle();
        expect(find.text('Lumière Estética y Spa'), findsNothing);
        expect(find.text('Hay cambios sin guardar'), findsNothing);
      },
    );

    testWidgets('sin cambios, o con ellos ya guardados, no se pregunta', (
      tester,
    ) async {
      await pumpSettings(tester);
      await tester.tap(find.text('Datos del negocio'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Horario'));
      await tester.pumpAndSettle();
      expect(find.text('Hay cambios sin guardar'), findsNothing);

      await tester.tap(find.text('Datos del negocio'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Nombre comercial'),
        'Lumière Estética y Spa',
      );
      await tester.pump();
      await save(tester);
      await tester.tap(find.text('Horario'));
      await tester.pumpAndSettle();
      expect(find.text('Hay cambios sin guardar'), findsNothing);
    });

    testWidgets(
      'quien llega a un centro sin poner en marcha va derecho a eso',
      (tester) async {
        await pumpSettings(tester);
        expect(find.text('Lo de mi cuenta'), findsOneWidget);
        setupVisits.value = 1;
        await tester.pumpAndSettle();
        expect(find.text('Lo de mi cuenta'), findsNothing);
        expect(find.byType(SetupPane), findsOneWidget);
      },
    );

    testWidgets('desde otra sección se llega derecho a la copia de los datos', (
      tester,
    ) async {
      await pumpSettings(tester);
      expect(find.text('TODO LO DEL CENTRO'), findsNothing);
      dataExportsVisits.value = 1;
      await tester.pumpAndSettle();
      expect(find.text('TODO LO DEL CENTRO'), findsOneWidget);
    });

    testWidgets(
      'las copias pedidas dicen qué son, quién las pidió y en qué están',
      (tester) async {
        await openData(tester);
        expect(find.text('TODO LO DEL CENTRO'), findsOneWidget);
        expect(
          find.textContaining('Lleva datos personales y de salud'),
          findsOneWidget,
        );
        expect(find.text('El centro entero'), findsNWidgets(3));
        expect(find.text('La ficha de Ana Torres'), findsOneWidget);
        expect(
          find.text('La pidió Valeria Quispe · el 15 nov 2026'),
          findsOneWidget,
        );
        expect(
          find.text('12,4 MB · Se puede guardar hasta el 22 nov 2026'),
          findsOneWidget,
        );
        expect(
          find.text('84 KB · Se puede guardar hasta el 21 nov 2026'),
          findsOneWidget,
        );
        expect(find.text('No se pudo preparar'), findsOneWidget);
        expect(find.text('Pide otra.'), findsOneWidget);
        expect(find.text('Caducada'), findsOneWidget);
        expect(find.textContaining('Ya no se puede guardar'), findsOneWidget);
        // Solo se guarda lo que está listo.
        expect(
          find.widgetWithText(OutlinedButton, 'Guardar'),
          findsNWidgets(2),
        );
      },
    );

    testWidgets(
      'una copia se pide, se prepara aparte y la lista avisa cuando está lista',
      (tester) async {
        await openData(tester);
        final prepare = find.widgetWithText(FilledButton, 'Preparar una copia');
        await reach(tester, prepare);
        expect(find.text('Preparándose…'), findsOneWidget);
        expect(find.textContaining('Se está preparando'), findsOneWidget);
        // Mientras se prepara no se pide otra.
        expect(tester.widget<FilledButton>(prepare).onPressed, isNull);

        // La lista se vuelve a leer sola hasta que está lista.
        final reads = exports.reads;
        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();
        expect(exports.reads, greaterThan(reads));
        expect(find.text('Preparándose…'), findsOneWidget);
        exports.finishPreparing();
        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();
        expect(find.text('Preparándose…'), findsNothing);
        expect(find.textContaining('2 KB · Se puede guardar'), findsOneWidget);
        expect(tester.widget<FilledButton>(prepare).onPressed, isNotNull);
        // Ya nada se prepara: deja de mirar.
        final settled = exports.reads;
        await tester.pump(const Duration(seconds: 10));
        expect(exports.reads, settled);
      },
    );

    testWidgets(
      'guardar una copia la descarga, la saca de la app y no la deja en ella',
      (tester) async {
        await openData(tester);
        final save = find.widgetWithText(OutlinedButton, 'Guardar');
        await reach(tester, save.first);
        expect(exports.fetched, ['e4']);
        expect(savedFiles, [('/tmp/exportacion-e4.zip', 'exportacion-e4.zip')]);
        expect(exports.discarded, ['/tmp/exportacion-e4.zip']);
        expect(find.text('Guardada'), findsOneWidget);

        // Cerrar el «Guardar como» no es un fallo, pero lo descargado tampoco se queda.
        saveAnswer = false;
        await reach(tester, save.at(1));
        expect(exports.fetched, ['e4', 'e3']);
        expect(savedFiles, hasLength(1));
        expect(exports.discarded, hasLength(2));
        expect(find.text('Guardada'), findsNothing);

        // Si el sistema no puede escribirlo, se dice.
        saveAnswer = null;
        await reach(tester, save.first);
        expect(exports.discarded, hasLength(3));
        expect(
          find.text('No se ha podido guardar. Inténtalo de nuevo.'),
          findsOneWidget,
        );

        // Y si no se puede descargar, también.
        exports.failure = const SettingsFailure(
          SettingsFailureReason.unreachable,
        );
        await reach(tester, save.first);
        expect(exports.fetched, hasLength(3));
        expect(
          find.text('No se ha podido guardar. Inténtalo de nuevo.'),
          findsNothing,
        );
      },
    );

    testWidgets(
      'el logo se elige de las imágenes de la tablet, se cambia y se quita',
      (tester) async {
        // Un PNG de un píxel: lo justo para que se pueda pintar.
        final png = base64Decode(
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
        );
        await pumpSettings(tester);
        await reach(tester, find.text('Datos del negocio'));
        final choose = find.widgetWithText(OutlinedButton, 'Elegir imagen');
        await tester.ensureVisible(choose);
        expect(find.text('Sin logo'), findsOneWidget);
        expect(find.widgetWithText(TextButton, 'Quitar'), findsNothing);

        // Cerrar el selector sin elegir no cambia nada; lo que no es una imagen, se dice.
        await reach(tester, choose);
        expect(business.logoNow, isNull);
        expect(askedSide, 512);
        imageUnreadable = true;
        await reach(tester, choose);
        expect(
          find.textContaining('no se ha podido leer como imagen'),
          findsOneWidget,
        );
        expect(business.logoNow, isNull);

        imageUnreadable = false;
        pickedImage = png;
        await reach(tester, choose);
        expect(business.logoNow, png);
        expect(find.text('Sin logo'), findsNothing);
        expect(find.textContaining('no se ha podido leer'), findsNothing);
        expect(find.widgetWithText(OutlinedButton, 'Cambiar'), findsOneWidget);

        // Quitarlo se confirma.
        await reach(tester, find.widgetWithText(TextButton, 'Quitar'));
        expect(
          find.text('El ticket volverá a salir sin logo.'),
          findsOneWidget,
        );
        await reach(tester, find.widgetWithText(TextButton, 'Cancelar'));
        expect(business.logoNow, png);
        await reach(tester, find.widgetWithText(TextButton, 'Quitar'));
        await reach(tester, find.widgetWithText(OutlinedButton, 'Quitar'));
        expect(business.logoNow, isNull);
        expect(find.text('Sin logo'), findsOneWidget);
      },
    );

    Future<void> openSetup(WidgetTester tester) async {
      await pumpSettings(tester);
      await reach(tester, find.text('Puesta en marcha'));
    }

    /// El botón de un paso, por el nombre del paso y el del botón. Un paso puede llamarse
    /// como su apartado de la lista: el del paso es el último.
    Finder stepAction(String step, String action) => find.descendant(
      of: find
          .ancestor(of: find.text(step).last, matching: find.byType(Row))
          .first,
      matching: find.widgetWithText(TextButton, action),
    );

    testWidgets('la puesta en marcha dice cómo va el centro y qué le falta', (
      tester,
    ) async {
      await openSetup(tester);
      // Siete de nueve pasos.
      expect(find.text('78 %'), findsOneWidget);
      expect(find.text('Tu centro ya puede dar citas.'), findsOneWidget);
      expect(find.text('Hecho'), findsNWidgets(7));
      expect(find.text('Falta'), findsNWidgets(2));
      // Lo que no deja rastro se marca; lo demás, no. Lo opcional ya está hecho.
      expect(find.widgetWithText(TextButton, 'Ya está'), findsOneWidget);
      expect(
        find.widgetWithText(TextButton, 'No lo voy a hacer'),
        findsNothing,
      );
      // Cada paso tiene un apartado al que ir.
      expect(find.widgetWithText(TextButton, 'Ir'), findsNWidgets(9));
    });

    testWidgets('si falta lo mínimo, dice qué para poder dar citas', (
      tester,
    ) async {
      await pumpSettings(tester);
      setup
        ..ready = false
        ..leavePending(SetupStep.resources)
        ..leavePending(SetupStep.team);
      await reach(tester, find.text('Puesta en marcha'));
      expect(
        find.text('Para dar citas falta: espacios, equipo.'),
        findsOneWidget,
      );
      expect(find.text('Falta para dar citas'), findsNWidgets(2));
    });

    testWidgets('un paso se marca, se descarta y lleva a su apartado', (
      tester,
    ) async {
      await pumpSettings(tester);
      setup.leavePending(SetupStep.documents);
      await reach(tester, find.text('Puesta en marcha'));
      // Seis de nueve pasos.
      expect(find.text('67 %'), findsOneWidget);
      await reach(tester, stepAction('Caja y reglas', 'Ya está'));
      expect(find.text('78 %'), findsOneWidget);
      expect(stepAction('Caja y reglas', 'Desmarcar'), findsOneWidget);
      await reach(tester, stepAction('Caja y reglas', 'Desmarcar'));
      expect(find.text('67 %'), findsOneWidget);

      await reach(tester, stepAction('Consentimientos', 'No lo voy a hacer'));
      expect(find.text('No se va a hacer'), findsOneWidget);
      expect(find.text('78 %'), findsOneWidget);
      await reach(tester, stepAction('Consentimientos', 'Sí lo voy a hacer'));
      expect(find.text('No se va a hacer'), findsNothing);

      // Si el servidor no deja, se dice.
      setup.failure = const SettingsFailure(SettingsFailureReason.unreachable);
      await reach(tester, stepAction('Caja y reglas', 'Ya está'));
      expect(find.text('67 %'), findsOneWidget);

      // «Ir» abre el apartado donde se hace.
      await reach(tester, stepAction('Espacios', 'Ir'));
      expect(find.text('CÓMO VA TU CENTRO'), findsNothing);
      // El apartado, en la lista y como título.
      expect(find.text('Espacios y máquinas'), findsNWidgets(2));
    });

    testWidgets(
      'del catálogo base se eligen servicios con su precio y quién los hace',
      (tester) async {
        await openSetup(tester);
        await reach(tester, stepAction('Servicios', 'Catálogo base'));
        expect(find.text('SERVICIOS HABITUALES'), findsOneWidget);
        expect(find.text('Faciales'), findsOneWidget);
        expect(find.text('Corporales'), findsOneWidget);
        // Lo que el centro ya tiene no se vuelve a ofrecer.
        expect(find.text('Ya lo tienes'), findsOneWidget);
        final boxes = find.byType(Checkbox);
        expect(tester.widget<Checkbox>(boxes.at(0)).onChanged, isNull);
        final adopt = find.byType(FilledButton);
        expect(tester.widget<FilledButton>(adopt).onPressed, isNull);

        // Marcado sin precio no vale; con precio, sí.
        await reach(tester, boxes.at(1));
        await reach(tester, boxes.at(2));
        expect(find.text('Añadir 2 servicios'), findsOneWidget);
        expect(tester.widget<FilledButton>(adopt).onPressed, isNull);
        final prices = find.widgetWithText(TextField, 'Precio');
        await tester.enterText(prices.at(0), '70');
        await tester.enterText(prices.at(1), '89,90');
        await tester.pump();
        expect(tester.widget<FilledButton>(adopt).onPressed, isNotNull);

        // De entrada los hacen todas; quitar a alguien la deja fuera.
        final professionals = (await catalog.catalog()).professionals;
        final everyone = {
          for (final professional in professionals) professional.id,
        };
        final first = professionals.first;
        await reach(tester, find.widgetWithText(OptionButton, first.name));
        await reach(tester, adopt);
        expect(setup.adopted!.prices, {'b2': 70.0, 'b3': 89.9});
        expect(setup.adopted!.professionalIds, everyone.difference({first.id}));
        // Vuelve a la puesta en marcha diciendo lo que ha hecho, y el catálogo se entera.
        expect(
          find.text('Se han añadido 2 servicios al catálogo.'),
          findsOneWidget,
        );
        expect(catalogChanged, 1);
      },
    );

    Future<void> openImport(WidgetTester tester) async {
      await pumpSettings(tester);
      await openLower(tester, 'Importar fichas');
    }

    Future<void> pickFile(WidgetTester tester) async {
      await reach(tester, find.text('Elegir el archivo'));
    }

    bool canImport(WidgetTester tester) =>
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, 'Importar'))
            .onPressed !=
        null;

    testWidgets('la plantilla se guarda fuera de la app y no se queda dentro', (
      tester,
    ) async {
      await openImport(tester);
      await reach(tester, find.text('Guardar la plantilla'));
      expect(savedFiles.single, (
        '/tmp/plantilla-1.xlsx',
        'plantilla-importacion.xlsx',
      ));
      expect(imports.discarded, ['/tmp/plantilla-1.xlsx']);
      expect(find.text('Plantilla guardada.'), findsOneWidget);

      // Si se cierra el «Guardar como», no se dice que se ha guardado.
      saveAnswer = false;
      await reach(tester, find.text('Guardar la plantilla'));
      expect(find.text('Plantilla guardada.'), findsNothing);
      expect(imports.discarded, hasLength(2));
    });

    testWidgets('el archivo elegido se enseña antes de crear nada', (
      tester,
    ) async {
      await openImport(tester);
      await pickFile(tester);
      // Se pide un Excel o un CSV, y se sube tal cual.
      expect(askedMimeTypes, contains('text/csv'));
      expect(imports.uploaded.single, ('clientas.xlsx', 120));
      expect(imports.confirmed, isEmpty);

      expect(find.text('clientas.xlsx'), findsOneWidget);
      expect(find.text('5 filas leídas'), findsOneWidget);
      expect(find.text('No valen · 1'), findsOneWidget);
      expect(find.text('Parecen repetidas · 2'), findsOneWidget);
      expect(find.text('Se importan · 2'), findsOneWidget);
      // Primero, lo que pide atención: la fila que no vale y por qué.
      expect(find.text('Fila 4'), findsOneWidget);
      expect(find.text('Rosa Quispe'), findsOneWidget);
      expect(find.text('Sin teléfono'), findsOneWidget);
      expect(find.text('Falta el teléfono'), findsOneWidget);
      expect(find.text('Luz Vega'), findsNothing);

      await reach(tester, find.text('Parecen repetidas · 2'));
      expect(
        find.text(
          'Mismo teléfono o documento que Ana Torres, que ya tiene ficha.',
        ),
        findsOneWidget,
      );
      expect(
        find.text('Mismo teléfono o documento que la fila 2.'),
        findsOneWidget,
      );

      await reach(tester, find.text('Se importan · 2'));
      expect(find.text('Carmen Soto'), findsOneWidget);
      expect(find.text('Importar 2 fichas'), findsOneWidget);
    });

    testWidgets('al importar se saltan las que parecen repetidas', (
      tester,
    ) async {
      await openImport(tester);
      await pickFile(tester);
      await reach(tester, find.text('Importar 2 fichas'));
      expect(imports.confirmed.single, ('imp-1', false));
      expect(find.text('Se han creado 2 fichas'), findsOneWidget);
      expect(
        find.text(
          '1 fila no valía. 2 parecían repetidas y no se han importado. '
          'Corrige el archivo y vuelve a subirlo: las que ya están no se '
          'repiten.',
        ),
        findsOneWidget,
      );
      // La puesta en marcha lo da por hecho: se vuelve a leer.
      expect(find.text('Elegir otro archivo'), findsOneWidget);
    });

    testWidgets('si se pide, se importan también las que parecen repetidas', (
      tester,
    ) async {
      await openImport(tester);
      await pickFile(tester);
      await reach(tester, find.byType(Switch));
      await reach(tester, find.text('Importar 4 fichas'));
      expect(imports.confirmed.single, ('imp-1', true));
      expect(find.text('Se han creado 4 fichas'), findsOneWidget);
      expect(
        find.text(
          '1 fila no valía. Corrige el archivo y vuelve a subirlo: las que '
          'ya están no se repiten.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('un archivo sin nada que importar no se puede confirmar', (
      tester,
    ) async {
      await pumpSettings(tester);
      imports.preview = const ClientImportPreview(
        id: 'imp-2',
        fileName: 'mal.csv',
        rows: [
          ImportRow(
            number: 2,
            status: ImportRowStatus.invalid,
            problems: ['Falta el nombre', 'El teléfono no es válido'],
          ),
        ],
      );
      await openLower(tester, 'Importar fichas');
      await pickFile(tester);
      expect(find.text('Sin nombre'), findsOneWidget);
      expect(
        find.text('Falta el nombre · El teléfono no es válido'),
        findsOneWidget,
      );
      expect(canImport(tester), isFalse);
      expect(find.byType(Switch), findsNothing);
      expect(
        find.text(
          'No hay ninguna fila que se pueda importar. Corrige el archivo y '
          'vuelve a elegirlo.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('un archivo largo se enseña por partes', (tester) async {
      await pumpSettings(tester);
      imports.preview = ClientImportPreview(
        id: 'imp-3',
        fileName: 'todas.xlsx',
        rows: [
          for (var number = 2; number < 122; number++)
            ImportRow(
              number: number,
              status: ImportRowStatus.valid,
              name: 'Ficha $number',
              phone: '+519000${number + 10000}',
            ),
        ],
      );
      await openLower(tester, 'Importar fichas');
      await pickFile(tester);
      expect(find.text('Se importan · 120'), findsOneWidget);
      expect(find.text('Ficha 51'), findsOneWidget);
      expect(find.text('Ficha 52'), findsNothing);
      await reach(tester, find.text('Ver 70 más'));
      expect(find.text('Ficha 101'), findsOneWidget);
      expect(find.text('Ver 20 más'), findsOneWidget);
    });

    testWidgets('si el archivo no vale, se dice qué le pasa', (tester) async {
      await openImport(tester);
      imports.failure = const SettingsFailure(
        SettingsFailureReason.importColumnsMissing,
      );
      await pickFile(tester);
      expect(
        find.textContaining('le faltan las columnas «Nombre» o «Teléfono»'),
        findsOneWidget,
      );
      imports.failure = const SettingsFailure(
        SettingsFailureReason.importTooManyRows,
      );
      await pickFile(tester);
      expect(find.textContaining('más de 2000 filas'), findsOneWidget);
      // Lo que no se puede ni leer, o pesa demasiado, no llega a subirse.
      fileUnreadable = true;
      await pickFile(tester);
      expect(
        find.textContaining('No se ha podido leer el archivo'),
        findsOneWidget,
      );
      expect(imports.uploaded, isEmpty);

      // Cerrar el selector sin elegir no es un fallo.
      fileUnreadable = false;
      pickedFile = null;
      await pickFile(tester);
      expect(find.textContaining('No se ha podido leer'), findsNothing);
      expect(find.text('DESDE UN ARCHIVO'), findsOneWidget);
    });

    Future<void> openReports(WidgetTester tester) async {
      await pumpSettings(tester);
      await openLower(tester, 'Informes');
    }

    testWidgets('los informes dicen cómo va el mes, junto a lo de antes', (
      tester,
    ) async {
      await openReports(tester);
      // De entrada, las ventas de lo que va de mes.
      expect(reports.asked.single, (
        block: ReportBlock.sales,
        span: ReportSpan.month,
        from: DateTime(2026, 11),
        to: DateTime(2026, 11, 18),
      ));
      expect(find.text('Este mes'), findsOneWidget);
      expect(
        find.text('1 nov – 18 nov 2026 · comparado con 1 oct – 18 oct 2026'),
        findsOneWidget,
      );
      // Arriba, las cifras principales, con cuánto han cambiado.
      expect(find.text('Facturación neta'), findsOneWidget);
      expect(find.text('S/\u00a04,250.00'), findsOneWidget);
      expect(find.text('Antes: S/\u00a03,900.50'), findsOneWidget);
      expect(find.text('9 %'), findsOneWidget);
      expect(find.bySemanticsLabel('Sube un 9 %'), findsOneWidget);
      expect(find.text('61'), findsOneWidget);
      expect(find.text('Antes: 58'), findsOneWidget);
      // Debajo, las demás, en lista: lo de ahora y lo de antes.
      expect(find.text('MÁS CIFRAS'), findsOneWidget);
      expect(find.text('Descuentos'), findsOneWidget);
      expect(find.text('S/\u00a0120.00'), findsOneWidget);
      expect(find.text('S/\u00a0150.00'), findsOneWidget);

      // Las tablas: cada celda como dice su columna, y una raya donde no hay dato.
      expect(find.text('POR MÉTODO DE PAGO'), findsOneWidget);
      expect(find.text('S/\u00a01,800.00'), findsOneWidget);
      expect(find.text('—'), findsOneWidget);
      expect(find.text('Nada en este periodo.'), findsOneWidget);
      // Una tabla larga se enseña por partes.
      expect(find.text('Método 9'), findsOneWidget);
      expect(find.text('Método 10'), findsNothing);
      await reach(tester, find.text('Ver 3 filas más'));
      expect(find.text('Método 12'), findsOneWidget);
    });

    testWidgets('se cambia de qué es el informe y de cuándo', (tester) async {
      await openReports(tester);
      await reach(tester, find.widgetWithText(OptionButton, 'Agenda'));
      expect(reports.asked.last.block, ReportBlock.agenda);
      expect(find.text('72,5 %'), findsOneWidget);
      expect(find.text('Antes: 68 %'), findsOneWidget);
      expect(find.text('90,5 h'), findsOneWidget);

      // La semana empieza en lunes, el 16, y se mira hasta hoy.
      await reach(tester, find.text('Semana'));
      expect(reports.asked.last, (
        block: ReportBlock.agenda,
        span: ReportSpan.week,
        from: DateTime(2026, 11, 16),
        to: DateTime(2026, 11, 18),
      ));
      expect(find.text('Esta semana'), findsOneWidget);
      // Aún no hay siguiente.
      final later = find.byTooltip('El periodo siguiente');
      expect(
        tester
            .widget<IconButton>(
              find.widgetWithIcon(IconButton, Icons.chevron_right),
            )
            .onPressed,
        isNull,
      );

      // Con la flecha se va a la anterior, entera, y de ahí a las de antes.
      await reach(tester, find.byTooltip('El periodo anterior'));
      expect(reports.asked.last, (
        block: ReportBlock.agenda,
        span: ReportSpan.week,
        from: DateTime(2026, 11, 9),
        to: DateTime(2026, 11, 15),
      ));
      expect(find.text('La semana pasada'), findsOneWidget);
      expect(
        find.text('9 nov – 15 nov 2026 · comparado con 2 nov – 8 nov 2026'),
        findsOneWidget,
      );
      await reach(tester, find.byTooltip('El periodo anterior'));
      // Más atrás ya no tiene nombre: se dice con sus fechas, una sola vez.
      expect(find.text('2 nov – 8 nov 2026'), findsOneWidget);
      expect(find.text('comparado con 26 oct – 1 nov 2026'), findsOneWidget);
      await reach(tester, later);
      await reach(tester, later);
      expect(find.text('Esta semana'), findsOneWidget);

      await reach(tester, find.text('Día'));
      expect(find.text('Hoy'), findsOneWidget);
      expect(reports.asked.last.span, ReportSpan.day);
      expect(
        find.text(
          '${dayLabel('es', DateTime(2026, 11, 18))} · comparado con '
          '${dayLabel('es', DateTime(2026, 11, 11))}',
        ),
        findsOneWidget,
      );
      await reach(tester, find.byTooltip('El periodo anterior'));
      expect(find.text('Ayer'), findsOneWidget);

      await reach(tester, find.text('Mes'));
      await reach(tester, find.byTooltip('El periodo anterior'));
      expect(find.text('El mes pasado'), findsOneWidget);
      expect(reports.asked.last, (
        block: ReportBlock.agenda,
        span: ReportSpan.month,
        from: DateTime(2026, 10),
        to: DateTime(2026, 10, 31),
      ));
      await reach(tester, find.byTooltip('El periodo anterior'));
      expect(find.text('Septiembre de 2026'), findsOneWidget);
    });

    testWidgets('unas fechas sueltas se eligen con sus dos días', (
      tester,
    ) async {
      await openReports(tester);
      // De entrada, los últimos treinta días.
      await reach(tester, find.text('Fechas'));
      expect(reports.asked.last, (
        block: ReportBlock.sales,
        span: ReportSpan.range,
        from: DateTime(2026, 10, 20),
        to: DateTime(2026, 11, 18),
      ));
      // Sin flechas: aquí no hay «anterior».
      expect(find.byTooltip('El periodo anterior'), findsNothing);

      pickedDate = DateTime(2026, 11, 2);
      await reach(tester, find.widgetWithText(OutlinedButton, 'Desde'));
      expect(reports.asked.last.from, DateTime(2026, 11, 2));
      // Un día que aún no ha pasado se queda en hoy.
      pickedDate = DateTime(2026, 12, 24);
      await reach(tester, find.widgetWithText(OutlinedButton, 'Hasta'));
      expect(reports.asked.last.to, DateTime(2026, 11, 18));
      pickedDate = DateTime(2026, 11, 8);
      await reach(tester, find.widgetWithText(OutlinedButton, 'Hasta'));
      expect(reports.asked.last, (
        block: ReportBlock.sales,
        span: ReportSpan.range,
        from: DateTime(2026, 11, 2),
        to: DateTime(2026, 11, 8),
      ));
    });

    testWidgets('sin movimiento no hay una pared de ceros', (tester) async {
      await pumpSettings(tester);
      reports.quiet = true;
      await openLower(tester, 'Informes');
      // Las principales siguen arriba; de lo demás, una línea.
      expect(find.text('Facturación neta'), findsOneWidget);
      expect(find.text('S/\u00a00.00'), findsOneWidget);
      expect(find.text('Nada más que contar de este periodo.'), findsOneWidget);
      expect(find.text('MÁS CIFRAS'), findsNothing);
      expect(find.text('Descuentos'), findsNothing);
    });

    testWidgets('un informe se guarda en Excel fuera de la app', (
      tester,
    ) async {
      await openReports(tester);
      await reach(tester, find.text('Guardar en Excel'));
      expect(reports.exported.single.block, ReportBlock.sales);
      expect(savedFiles.single, (
        '/tmp/informe-1.xlsx',
        'informe-ventas-2026-11-01-a-2026-11-18.xlsx',
      ));
      expect(reports.discarded, ['/tmp/informe-1.xlsx']);
      expect(find.text('Guardado.'), findsOneWidget);
    });

    testWidgets('si el informe no carga, se dice y se reintenta', (
      tester,
    ) async {
      await pumpSettings(tester);
      reports.failure = const SettingsFailure(
        SettingsFailureReason.unreachable,
      );
      await openLower(tester, 'Informes');
      // El proveedor reintenta solo: basta con ver que se dice mientras falla.
      expect(reports.asked.length, lessThanOrEqualTo(1));
      expect(find.text('Guardar en Excel'), findsOneWidget);
    });

    testWidgets('el registro dice quién ha visto qué de la ficha de quién', (
      tester,
    ) async {
      await pumpSettings(tester);
      await openLower(tester, 'Accesos a fichas clínicas');
      expect(reports.accessPages, [0]);
      expect(find.text('Carla Rojas'), findsOneWidget);
      expect(
        find.text('Vio la ficha clínica de Camila Paredes Ríos'),
        findsOneWidget,
      );
      expect(find.text('Vio una foto de una ficha suprimida'), findsOneWidget);

      await reach(tester, find.text('Ver más antiguos'));
      expect(reports.accessPages, [0, 1]);
      expect(find.text('Alguien del equipo'), findsOneWidget);
      expect(find.text('Vio una nota de sesión de Ana Torres'), findsOneWidget);
      // No quedan más.
      expect(find.text('Ver más antiguos'), findsNothing);
    });

    testWidgets('el registro de actividad dice quién cambió qué, y cuándo', (
      tester,
    ) async {
      await pumpSettings(tester);
      await openLower(tester, 'Registro de actividad');
      expect(reports.activityPages, [0]);
      expect(find.text('Cierre de caja'), findsOneWidget);
      // Su nombre sale en la línea de lo que hizo y entre las personas por las que filtrar.
      expect(find.text('Valeria Quispe'), findsNWidgets(2));
      // Lo que hizo la plataforma desde su panel se dice así.
      expect(find.text('Cambio en los módulos del centro'), findsOneWidget);
      expect(find.text('El equipo de la plataforma'), findsOneWidget);

      await reach(tester, find.text('Ver anteriores'));
      expect(reports.activityPages, [0, 1]);
      // Una acción que esta versión no conoce no se pierde: sale con su código.
      expect(find.text('Otro cambio (ALGO_NUEVO)'), findsOneWidget);
      expect(find.text('Alguien que ya no está en el equipo'), findsOneWidget);
      expect(find.text('Ver anteriores'), findsNothing);
    });

    testWidgets('el registro se puede ver solo de hoy o de los últimos días', (
      tester,
    ) async {
      await pumpSettings(tester);
      await openLower(tester, 'Registro de actividad');
      // Al entrar, todo.
      expect(reports.activitySince, [null]);

      await reach(tester, find.text('Últimos 7 días'));
      // Se empieza otra vez por lo más reciente, desde hace seis días a medianoche.
      expect(reports.activityPages, [0, 0]);
      final now = DateTime.now();
      expect(
        reports.activitySince.last,
        DateTime(now.year, now.month, now.day - 6),
      );

      await reach(tester, find.text('Hoy'));
      expect(
        reports.activitySince.last,
        DateTime(now.year, now.month, now.day),
      );
      await reach(tester, find.text('Todo'));
      expect(reports.activitySince.last, isNull);
    });

    testWidgets('el registro se puede ver de una sola persona del equipo', (
      tester,
    ) async {
      await pumpSettings(tester);
      await openLower(tester, 'Registro de actividad');
      // Al entrar, lo de todo el equipo.
      expect(reports.activityOf, [null]);
      final person = team.members.first;

      await reach(
        tester,
        find.widgetWithText(OptionButton, person.data.fullName),
      );
      // Se empieza otra vez por lo más reciente, ya solo con lo suyo.
      expect(reports.activityPages, [0, 0]);
      expect(reports.activityOf.last, person.id);

      await reach(tester, find.text('Todo el equipo'));
      expect(reports.activityOf.last, isNull);
    });

    testWidgets('sin ficha clínica no hay registro de accesos', (tester) async {
      await pumpSettings(tester, clinicalRecord: false);
      await tester.scrollUntilVisible(
        find.text('Informes'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Accesos a fichas clínicas'), findsNothing);
    });

    testWidgets('sin ficha clínica no hay vigencia del cuestionario', (
      tester,
    ) async {
      await openBookingRules(tester, clinicalRecord: false);
      expect(find.text('RESERVAS Y FALTAS'), findsOneWidget);
      expect(find.text('CUESTIONARIO DE SALUD'), findsNothing);
    });
  });

  test(
    'del catálogo base se adopta lo elegido cuando todo tiene su precio',
    () {
      BaseCatalogChoice choice(Map<String, double?> prices) =>
          BaseCatalogChoice(prices: prices, professionalIds: const {});
      expect(choice(const {}).valid, isFalse);
      expect(choice(const {'a': 30, 'b': null}).valid, isFalse);
      expect(choice(const {'a': -1}).valid, isFalse);
      // Gratis vale, y no decir quién lo hace también: se dice después.
      expect(choice(const {'a': 0, 'b': 45.5}).valid, isTrue);
    },
  );

  test('de la puesta en marcha se sabe qué falta para dar citas', () {
    SetupStepState state(
      SetupStep step,
      SetupStatus status, {
      bool minimum = false,
    }) => SetupStepState(
      step: step,
      status: status,
      minimum: minimum,
      manual: false,
      skippable: false,
    );
    final progress = SetupProgress(
      steps: [
        state(SetupStep.businessData, SetupStatus.pending),
        state(SetupStep.openingHours, SetupStatus.done, minimum: true),
        state(SetupStep.catalog, SetupStatus.pending, minimum: true),
        state(SetupStep.team, SetupStatus.pending, minimum: true),
      ],
      percent: 25,
      readyToBook: false,
    );
    expect(progress.missingToBook, [SetupStep.catalog, SetupStep.team]);
  });

  test('lo que pesa un archivo se dice en la unidad que se entiende', () {
    expect(fileSizeText('es', 0), '0 KB');
    expect(fileSizeText('es', 300), '1 KB');
    expect(fileSizeText('es', 85000), '84 KB');
    expect(fileSizeText('es', 13002342), '12,4 MB');
    expect(
      fileSizeText('es', 2 * 1024 * 1024 * 1024 + 300 * 1024 * 1024),
      '2,3 GB',
    );
  });

  test('de las copias se sabe si alguna se prepara, y si es la del centro', () {
    DataExport export(
      String id,
      DataExportStatus status, {
      bool wholeCenter = true,
    }) => DataExport(
      id: id,
      wholeCenter: wholeCenter,
      clientName: wholeCenter ? null : 'Ana Torres',
      status: status,
      fileName: '$id.zip',
      sizeBytes: 0,
      requestedBy: 'Valeria Quispe',
      requestedAt: DateTime(2026, 11, 20),
      availableUntil: null,
    );
    final quiet = DataExports([
      export('a', DataExportStatus.ready),
      export('b', DataExportStatus.failed),
    ]);
    expect(quiet.anyPreparing, isFalse);
    expect(quiet.centerPreparing, isFalse);
    // La de una ficha se prepara, pero la del centro se puede pedir.
    final client = DataExports([
      export('c', DataExportStatus.preparing, wholeCenter: false),
    ]);
    expect(client.anyPreparing, isTrue);
    expect(client.centerPreparing, isFalse);
    expect(
      DataExports([export('d', DataExportStatus.preparing)]).centerPreparing,
      isTrue,
    );
  });

  group('los dispositivos del centro', () {
    CenterDevice device(
      String id, {
      DateTime? lastUsedAt,
      DateTime? unlinkedAt,
      bool current = false,
    }) => CenterDevice(
      id: id,
      name: id,
      kind: DeviceKind.tablet,
      linkedAt: DateTime(2026, 1, 1),
      lastUsedAt: lastUsedAt,
      unlinkedAt: unlinkedAt,
      linked: unlinkedAt == null,
      current: current,
    );

    test(
      'con acceso: primero el que se usa y después los de uso más reciente',
      () {
        final devices = CenterDevices([
          device('viejo', lastUsedAt: DateTime(2026, 3, 1)),
          device('sin usar'),
          device('este', lastUsedAt: DateTime(2026, 2, 1), current: true),
          device('reciente', lastUsedAt: DateTime(2026, 11, 1)),
          device('fuera', unlinkedAt: DateTime(2026, 5, 1)),
          device('fuera antes', unlinkedAt: DateTime(2026, 4, 1)),
        ]);
        expect(
          [for (final device in devices.linked) device.id],
          ['este', 'reciente', 'viejo', 'sin usar'],
        );
        expect(
          [for (final device in devices.unlinked) device.id],
          ['fuera', 'fuera antes'],
        );
      },
    );

    testWidgets('el último uso se dice como de palabra', (tester) async {
      late AppLocalizations l10n;
      await tester.pumpWidget(
        inApp(
          Builder(
            builder: (context) {
              l10n = AppLocalizations.of(context);
              return const SizedBox();
            },
          ),
        ),
      );
      final now = DateTime(2026, 11, 20, 18, 30);
      String used(DateTime moment) => deviceLastUse(l10n, 'es', moment, now);
      expect(used(DateTime(2026, 11, 20, 9, 5)), 'Último uso: hoy, 09:05');
      // Ayer es el día anterior, aunque hayan pasado menos de 24 horas.
      expect(used(DateTime(2026, 11, 19, 23, 50)), 'Último uso: ayer, 23:50');
      expect(used(DateTime(2026, 11, 8, 17, 30)), 'Último uso: el 8 nov 2026');
    });
  });

  group('el texto de un mensaje', () {
    const reminder = MessageKind.appointmentReminder;
    const receipt = MessageKind.receiptDelivery;

    test('los servicios solo se ofrecen en los mensajes de una cita', () {
      for (final kind in MessageKind.values) {
        expect(
          kind.fieldsFor(MessageChannel.email).contains(MessageField.services),
          kind == reminder || kind == MessageKind.rescheduleNotice,
        );
        expect(
          kind.fieldsFor(MessageChannel.email).length,
          kind.aboutAppointment ? 9 : 8,
        );
        // El enlace al comprobante solo va en su WhatsApp.
        expect(
          kind.fieldsFor(MessageChannel.whatsapp).contains(MessageField.link),
          kind == receipt,
        );
        expect(
          kind.fieldsFor(MessageChannel.email).contains(MessageField.link),
          isFalse,
        );
      }
    });

    test('se le dice qué le falta para guardarse', () {
      MessageFlaw? flaw(
        String body, {
        String subject = '',
        MessageKind kind = reminder,
        MessageChannel channel = MessageChannel.whatsapp,
      }) => MessageText(subject: subject, body: body).flawFor(kind, channel);

      expect(flaw('  '), MessageFlaw.noBody);
      expect(flaw('Hola'), isNull);
      // Un correo lleva asunto; un WhatsApp, no.
      expect(
        flaw('Hola', channel: MessageChannel.email),
        MessageFlaw.noSubject,
      );
      expect(
        flaw('Hola', subject: 'Tu cita', channel: MessageChannel.email),
        isNull,
      );
      // Lo que va entre llaves es un dato que ese mensaje sabe rellenar.
      expect(flaw('Hola, {{ client.firstName }}: {{services}}'), isNull);
      expect(flaw('Hola, {{cliente}}'), MessageFlaw.strangeField);
      expect(
        flaw(
          'Tu compra',
          subject: '{{fecha}}',
          kind: receipt,
          channel: MessageChannel.email,
        ),
        MessageFlaw.strangeField,
      );
      expect(
        flaw(
          '{{services}}',
          subject: 'Tu compra',
          kind: receipt,
          channel: MessageChannel.email,
        ),
        MessageFlaw.strangeField,
      );
      expect(flaw('Hola, {{client.firstName}'), MessageFlaw.looseBraces);
      expect(flaw('Hola, client.firstName}}'), MessageFlaw.looseBraces);
      expect(
        const MessageText(body: 'A {{cliente}} y a {{otro}}')
            .strangerIn(reminder, MessageChannel.email),
        '{{cliente}}',
      );
    });

    test(
      'se rellena como al enviarlo: lo que no tiene valor se queda vacío',
      () {
        const text = MessageText(
          subject: 'Tu cita del {{date}}',
          body: 'Hola, {{client.firstName}}. Llama al {{center.phone}} o al {{center.whatsapp}}.',
        );
        expect(text.used, {
          MessageField.date,
          MessageField.clientFirstName,
          MessageField.centerPhone,
          MessageField.centerWhatsapp,
        });
        final filled = text.filled(const {
          MessageField.date: '21/11/2026',
          MessageField.clientFirstName: 'Ana',
          MessageField.centerPhone: '(01) 444 5566',
          MessageField.centerWhatsapp: '',
        });
        expect(filled.subject, 'Tu cita del 21/11/2026');
        expect(filled.body, 'Hola, Ana. Llama al (01) 444 5566 o al .');
      },
    );

    test(
      'una línea cuyos datos están todos vacíos no sale, como al enviarlo',
      () {
        const text = MessageText(
          subject: 'Tu cita en {{center.address}}',
          body:
              'Hola, {{client.firstName}}:\n\nServicios: {{services}}.\n'
              'Dirección: {{center.address}}.\n\n'
              'Llama al {{center.phone}} o escribe al {{center.whatsapp}}.\n\n'
              'Te esperamos.\n{{center.address}}',
        );
        final filled = text.filled(const {
          MessageField.clientFirstName: 'Ana',
          MessageField.services: 'Corte, Manicura',
          MessageField.centerAddress: '',
          MessageField.centerPhone: ' ',
        });
        // El mismo caso, con el mismo resultado, que la prueba del servidor.
        expect(
          filled.body,
          'Hola, Ana:\n\nServicios: Corte, Manicura.\n\nTe esperamos.',
        );
        expect(filled.subject, 'Tu cita en ');
      },
    );

    test('se guarda sin espacios de más, y dos iguales son el mismo', () {
      expect(
        const MessageText(subject: ' Tu cita ', body: ' Hola \n').clean,
        const MessageText(subject: 'Tu cita', body: 'Hola'),
      );
      expect(
        const MessageText(body: 'Hola') == const MessageText(body: 'Adiós'),
        isFalse,
      );
    });
  });

  group('las reglas de citas', () {
    BookingRules rules({
      int? late = 24,
      int? hold = 48,
      bool noShowEnabled = false,
      NoShowRule noShow = const NoShowRule(),
    }) => BookingRules(
      slotMinutes: 15,
      lateCancellationHours: late,
      depositHoldHours: hold,
      noShowEnabled: noShowEnabled,
      noShow: noShow,
      remindersEnabled: true,
      reminderMinute: 600,
    );

    test('la regla por faltas necesita sus cuatro datos, y que valgan', () {
      const full = NoShowRule(
        count: 2,
        months: 6,
        kind: NoShowDepositKind.percent,
        value: 50,
      );
      expect(const NoShowRule().complete, isFalse);
      expect(full.complete, isTrue);
      expect(
        const NoShowRule(
          count: 2,
          months: 6,
          kind: NoShowDepositKind.percent,
        ).complete,
        isFalse,
      );
      expect(
        const NoShowRule(
          count: 2,
          months: 6,
          kind: NoShowDepositKind.percent,
          value: 101,
        ).complete,
        isFalse,
      );
      // Un importe sí puede pasar de cien.
      expect(
        const NoShowRule(
          count: 1,
          months: 60,
          kind: NoShowDepositKind.fixed,
          value: 150,
        ).complete,
        isTrue,
      );
      expect(
        const NoShowRule(
          count: 0,
          months: 61,
          kind: NoShowDepositKind.fixed,
          value: 10,
        ).complete,
        isFalse,
      );
    });

    test('valen con sus horas dentro de lo que el centro puede elegir', () {
      expect(rules().valid, isTrue);
      // Con 0 horas una cancelación nunca es tardía; el hueco se guarda al menos una.
      expect(rules(late: 0).valid, isTrue);
      expect(rules(hold: 0).valid, isFalse);
      expect(rules(late: null).valid, isFalse);
      expect(rules(late: 721).valid, isFalse);
      // Apagada, la regla por faltas no estorba; encendida y a medias, sí.
      expect(rules(noShow: const NoShowRule(count: 2)).valid, isTrue);
      expect(rules(noShowEnabled: true).valid, isFalse);
      expect(rules() == rules(), isTrue);
      expect(rules() == rules(late: 12), isFalse);
    });

    test('un cuestionario vale entre uno y ciento veinte meses', () {
      expect(validQuestionnaireMonths(12), isTrue);
      expect(validQuestionnaireMonths(0), isFalse);
      expect(validQuestionnaireMonths(121), isFalse);
      expect(validQuestionnaireMonths(null), isFalse);
    });
  });

  group('lo que pide un servicio', () {
    test('el consentimiento arrastra el registro completo, y las preguntas el cuestionario', () {
      const nothing = ServiceRequirements();
      expect(nothing.effectiveRegistration, RegistrationLevel.walkIn);
      expect(nothing.asksHealth, isFalse);

      final signed = nothing.withConsent('c');
      expect(signed.registrationForced, isTrue);
      expect(signed.effectiveRegistration, RegistrationLevel.full);
      expect(signed.settled.registration, RegistrationLevel.full);
      // Al quitarlo, el registro vuelve a ser el que se eligió.
      expect(signed.withConsent(null), nothing);

      final asked = nothing.withHealth(asked: true, questionsId: 'q');
      expect(asked.asksHealth, isTrue);
      expect(asked.settled.healthQuestionnaire, isTrue);
      // Sin cuestionario no hay preguntas propias.
      expect(asked.withHealth(asked: false).questionsId, isNull);
      expect(asked.withHealth(asked: false), nothing);
      // Lo demás no se toca al cambiar una cosa.
      final full = asked
          .withConsent('c')
          .withNotes('n')
          .withPhotos(PhotosPolicy.required)
          .withRegistration(RegistrationLevel.basic);
      expect(full.questionsId, 'q');
      expect(full.consentId, 'c');
      expect(full.notesId, 'n');
      expect(full.photos, PhotosPolicy.required);
      expect(full.registration, RegistrationLevel.basic);
    });
  });

  group('una plantilla de notas', () {
    const zone = NoteField(label: 'Zona', kind: NoteFieldKind.text);

    test('a un campo se le dice qué le falta', () {
      expect(const NoteField.fresh().flaw, NoteFieldFlaw.noLabel);
      expect(zone.flaw, isNull);
      final list = zone.withKind(NoteFieldKind.select);
      expect(list.options, ['', '']);
      expect(list.flaw, NoteFieldFlaw.options);
      expect(list.withOption(0, 'I').withoutOption(1).flaw, isNull);
      expect(
        list.withOption(0, 'I').withOption(1, ' I ').flaw,
        NoteFieldFlaw.options,
      );
      // Al dejar de ser de lista pierde sus opciones.
      expect(
        list.withOption(0, 'I').withKind(NoteFieldKind.number).options,
        isEmpty,
      );
    });

    test('vale con nombre y campos completos que no se llamen igual', () {
      NoteTemplateData data(List<NoteField> fields, {String name = 'Láser'}) =>
          NoteTemplateData(name: name, fields: fields);
      expect(data([zone]).valid, isTrue);
      expect(data([zone], name: ' ').valid, isFalse);
      expect(data(const []).valid, isFalse);
      expect(data([zone, const NoteField.fresh()]).valid, isFalse);
      final twice = data([zone, zone.withLabel(' zona ')]);
      expect(twice.repeatedLabels, isTrue);
      expect(twice.valid, isFalse);
      // Se guarda sin espacios de más, y dos iguales son la misma.
      expect(
        data([zone.withLabel(' Zona ')], name: ' Láser ').clean,
        data([zone]),
      );
    });

    test('cada paso que se puede saltar existe con su módulo', () {
      List<SkipStep> offered({required bool record, required bool photos}) => [
        for (final step in SkipStep.values)
          if (step.offered(clinicalRecord: record, clinicalPhotos: photos))
            step,
      ];

      // Una peluquería: lo que vale para cualquier negocio.
      expect(offered(record: false, photos: false), [
        SkipStep.any,
        SkipStep.registration,
        SkipStep.privacyPolicy,
      ]);
      // Con ficha clínica pero sin fotos: ni las fotos ni su autorización.
      expect(offered(record: true, photos: false), [
        SkipStep.any,
        SkipStep.registration,
        SkipStep.privacyPolicy,
        SkipStep.healthQuestionnaire,
        SkipStep.sessionNotes,
      ]);
      expect(offered(record: true, photos: true), SkipStep.values);
    });
  });

  group('las preguntas de un cuestionario', () {
    const yesNo = TemplateQuestion(
      id: 'a',
      text: '¿Fuma?',
      kind: AnswerKind.yesNo,
      alertOn: [TemplateQuestion.yes],
    );

    test('a una pregunta se le dice qué le falta', () {
      expect(const TemplateQuestion.fresh('n').flaw, QuestionFlaw.noText);
      expect(yesNo.flaw, isNull);
      final choice = yesNo.withKind(AnswerKind.choice);
      // Empieza con dos opciones por escribir, y sin los avisos de antes.
      expect(choice.options, ['', '']);
      expect(choice.alertOn, isEmpty);
      expect(choice.flaw, QuestionFlaw.options);
      expect(choice.withOption(0, 'Poco').withOption(1, ' poco ').flaw, isNull);
      expect(
        choice.withOption(0, 'Poco').withOption(1, 'Poco').flaw,
        QuestionFlaw.options,
      );
      expect(choice.withOption(0, 'Poco').withOption(1, 'Mucho').flaw, isNull);
    });

    test('una opción que avisaba sigue avisando al cambiarle el texto, y deja de hacerlo al quitarla', () {
      final choice = yesNo
          .withKind(AnswerKind.choice)
          .withOption(0, 'Poco')
          .withOption(1, 'Mucho')
          .withNewOption()
          .withOption(2, 'Nada')
          .toggleAlert('Mucho');
      expect(choice.answers, ['Poco', 'Mucho', 'Nada']);
      expect(choice.withOption(1, 'Muchísimo').alertOn, ['Muchísimo']);
      expect(choice.withoutOption(1).alertOn, isEmpty);
      expect(choice.withoutOption(1).options, ['Poco', 'Nada']);
      expect(choice.toggleAlert('Mucho').alertOn, isEmpty);
      // De texto libre no avisa con nada.
      expect(choice.withKind(AnswerKind.text).answers, isEmpty);
    });

    test('se guarda sin espacios de más, y dos iguales son la misma', () {
      final typed = yesNo.withText('  ¿Fuma?  ');
      expect(typed == yesNo, isFalse);
      expect(typed.clean, yesNo);
      expect(
        const TemplateContent(body: 'Hola', questions: [yesNo]),
        const TemplateContent(body: 'Hola', questions: [yesNo]),
      );
      expect(
        const TemplateContent(questions: [yesNo]) ==
            TemplateContent(
              questions: [yesNo.toggleAlert(TemplateQuestion.no)],
            ),
        isFalse,
      );
    });

    test(
      'un cuestionario vale con preguntas completas; un texto, con texto',
      () {
        const health = TemplateKind.healthQuestionnaire;
        expect(const TemplateContent(body: 'Hola').validFor(health), isFalse);
        expect(
          const TemplateContent(questions: [yesNo]).validFor(health),
          isTrue,
        );
        expect(
          const TemplateContent(questions: [yesNo, TemplateQuestion.fresh('n')])
              .validFor(health),
          isFalse,
        );
        expect(
          const TemplateContent(body: ' ').validFor(TemplateKind.consent),
          isFalse,
        );
        expect(
          const TemplateContent(body: 'Acepto.').validFor(TemplateKind.consent),
          isTrue,
        );
        expect(TemplateKind.treatmentQuestions.single, isFalse);
        expect(health.single, isTrue);
        expect(health.forEveryClient, isFalse);
        expect(health.fields, isEmpty);
      },
    );
  });

  group('los documentos del centro', () {
    CenterTemplate template({
      String id = 'a',
      String name = 'Láser',
      bool active = true,
      TemplateVersion? current,
      TemplateVersion? draft,
    }) => CenterTemplate(
      id: id,
      kind: TemplateKind.consent,
      name: name,
      active: active,
      libraryUpdate: false,
      current: current,
      draft: draft,
    );

    test(
      'un borrador que dice lo mismo que lo que está en uso no es un cambio',
      () {
        const inUse = TemplateVersion(
          number: 2,
          content: TemplateContent(body: 'Uno'),
        );
        expect(template(current: inUse).pendingChanges, isFalse);
        expect(
          template(
            current: inUse,
            draft: const TemplateVersion(
              number: 3,
              content: TemplateContent(body: 'Uno'),
            ),
          ).pendingChanges,
          isFalse,
        );
        expect(
          template(
            current: inUse,
            draft: const TemplateVersion(
              number: 3,
              content: TemplateContent(body: 'Otro'),
            ),
          ).pendingChanges,
          isTrue,
        );
      },
    );

    test(
      'se edita desde el borrador y, si no hay, desde lo que está en uso',
      () {
        const inUse = TemplateVersion(
          number: 2,
          content: TemplateContent(body: 'Uno'),
        );
        const draft = TemplateVersion(
          number: 3,
          content: TemplateContent(body: 'Otro'),
        );
        expect(template().editable.body, '');
        expect(template().nextNumber, 1);
        expect(template(current: inUse).editable.body, 'Uno');
        expect(template(current: inUse).nextNumber, 3);
        expect(template(current: inUse, draft: draft).editable.body, 'Otro');
        expect(template(current: inUse, draft: draft).nextNumber, 3);
      },
    );

    test('de la biblioteca se ofrece lo que el centro no ha copiado ya', () {
      final templates = CenterTemplates(
        all: [
          template(id: 'b', name: 'Peeling', active: false),
          template(name: 'depilación LÁSER'),
        ],
        library: const [
          LibraryText(
            id: 'l1',
            kind: TemplateKind.consent,
            name: 'Depilación láser',
          ),
          LibraryText(id: 'l2', kind: TemplateKind.consent, name: 'Botox'),
          LibraryText(
            id: 'l3',
            kind: TemplateKind.privacyPolicy,
            name: 'Privacidad',
          ),
        ],
      );
      expect(
        templates.startingPoints(TemplateKind.consent).map((text) => text.id),
        ['l2'],
      );
      expect(
        templates.startingPoints(TemplateKind.privacyPolicy).map((t) => t.id),
        ['l3'],
      );
      // Primero los que se usan.
      expect(templates.of(TemplateKind.consent).map((t) => t.id), ['a', 'b']);
    });

    test('lo que se acepta al registrarse no lleva campos de la cita', () {
      expect(TemplateKind.consent.fields, TemplateField.values);
      expect(
        TemplateKind.privacyPolicy.fields,
        isNot(contains(TemplateField.serviceName)),
      );
      expect(
        TemplateField.professionalLicense.token,
        '{{professional.licenseNumber}}',
      );
    });
  });

  group('un rato con su día y sus horas', () {
    test('si cabe en un día se dice una vez; si no, de cuándo a cuándo', () {
      final morning = DateTime(2026, 12, 1, 10);
      expect(
        spanLabel('es', morning, DateTime(2026, 12, 1, 12)),
        '${dayLabel('es', morning)} · 10:00 – 12:00',
      );
      final friday = DateTime(2026, 12, 4, 20, 30);
      expect(
        spanLabel('es', morning, friday),
        '${dayLabel('es', morning)} · 10:00 → ${dayLabel('es', friday)} · 20:30',
      );
    });

    test('un bloqueo acaba después de empezar', () {
      ResourceBlockData block(DateTime to) => ResourceBlockData(
        kind: ResourceKind.room,
        resourceId: 'r1',
        from: DateTime(2026, 12, 1, 10),
        to: to,
      );
      expect(block(DateTime(2026, 12, 1, 10, 1)).valid, isTrue);
      expect(block(DateTime(2026, 12, 1, 10)).valid, isFalse);
      expect(block(DateTime(2026, 11, 30, 23)).valid, isFalse);
    });
  });

  group('los tiempos y el adelanto de un servicio', () {
    ServiceTiming timing(
      List<ServicePhase> phases, {
      int? cleanup = 0,
      int? days,
    }) => ServiceTiming(
      phases: phases,
      cleanupMinutes: cleanup,
      cleanupBusy: false,
      minDaysBetween: days,
    );
    const work = ServicePhase(kind: PhaseKind.work, minutes: 30);
    const wait = ServicePhase(kind: PhaseKind.wait, minutes: 20);

    test(
      'por fases se empieza y se acaba trabajando, y cada fase dura algo',
      () {
        expect(timing(const []).valid, isTrue);
        expect(timing(const [work, wait, work]).valid, isTrue);
        expect(timing(const [work, wait, work]).phasedMinutes, 80);
        expect(timing(const [wait, work]).valid, isFalse);
        expect(timing(const [work, wait]).valid, isFalse);
        expect(
          timing(const [
            work,
            ServicePhase(kind: PhaseKind.wait, minutes: null),
            work,
          ]).valid,
          isFalse,
        );
      },
    );

    test('la limpieza va de 0 a 240 minutos y los días entre sesiones son opcionales', () {
      expect(timing(const [], cleanup: 240).valid, isTrue);
      expect(timing(const [], cleanup: 241).valid, isFalse);
      expect(timing(const [], cleanup: null).valid, isFalse);
      expect(timing(const [], days: 28).valid, isTrue);
      expect(timing(const [], days: 0).valid, isFalse);
    });

    test('el adelanto es ninguno, un importe o un porcentaje hasta 100', () {
      expect(ServiceDeposit.none.valid, isTrue);
      expect(
        const ServiceDeposit(kind: DepositKind.fixed, value: 50).valid,
        isTrue,
      );
      expect(const ServiceDeposit(kind: DepositKind.fixed).valid, isFalse);
      expect(
        const ServiceDeposit(kind: DepositKind.fixed, value: 0).valid,
        isFalse,
      );
      expect(
        const ServiceDeposit(kind: DepositKind.percent, value: 100).valid,
        isTrue,
      );
      expect(
        const ServiceDeposit(kind: DepositKind.percent, value: 100.5).valid,
        isFalse,
      );
    });
  });

  group('lo esencial de un servicio', () {
    ServiceBasics basics({
      String name = 'Corte',
      String? categoryId = 'c1',
      double? price = 40,
      int? minutes = 30,
    }) => ServiceBasics(
      name: name,
      categoryId: categoryId,
      price: price,
      durationMinutes: minutes,
      professionalIds: const {},
      active: true,
    );

    test('necesita nombre, categoría y precio', () {
      expect(basics().valid(needsDuration: true), isTrue);
      expect(basics(name: '').valid(needsDuration: true), isFalse);
      expect(basics(categoryId: null).valid(needsDuration: true), isFalse);
      expect(basics(price: null).valid(needsDuration: true), isFalse);
      // Gratis vale: una revisión de cortesía.
      expect(basics(price: 0).valid(needsDuration: true), isTrue);
    });

    test('la duración del servicio hace falta si a alguna variante le falta la suya', () {
      ServiceSheet sheet(List<ServiceVariant> variants, {int? phased}) =>
          ServiceSheet(
            id: 's',
            basics: basics(),
            variants: variants,
            timing: phased == null
                ? plainTiming
                : ServiceTiming(
                    phases: [
                      ServicePhase(kind: PhaseKind.work, minutes: phased),
                    ],
                    cleanupMinutes: 0,
                    cleanupBusy: false,
                    minDaysBetween: null,
                  ),
            deposit: ServiceDeposit.none,
            levelPrices: const {},
            professionalPrices: const {},
            roomIds: const {},
            equipmentIds: const {},
          );
      const timed = ServiceVariant(name: 'Axilas', durationMinutes: 20);
      const untimed = ServiceVariant(name: 'Piernas');
      expect(sheet(const []).needsDuration, isTrue);
      expect(sheet(const [timed]).needsDuration, isFalse);
      expect(sheet(const [timed, untimed]).needsDuration, isTrue);
      expect(sheet(const [], phased: 80).needsDuration, isFalse);
      expect(untimed.valid, isTrue);
      expect(const ServiceVariant(name: '').valid, isFalse);
      expect(
        const ServiceVariant(name: 'Larga', durationMinutes: 2000).valid,
        isFalse,
      );
    });

    test(
      'la duración puede faltar solo si la ponen sus variantes o sus fases',
      () {
        expect(basics(minutes: null).valid(needsDuration: true), isFalse);
        expect(basics(minutes: null).valid(needsDuration: false), isTrue);
        expect(basics(minutes: 0).valid(needsDuration: false), isFalse);
        expect(basics(minutes: 1441).valid(needsDuration: true), isFalse);
      },
    );
  });

  group('el horario de quien tiene la sesión', () {
    late FakeStaffScheduleGateway staff;

    Future<void> pumpOwn(WidgetTester tester, String employeeId) async {
      useTabletScreen(tester);
      staff = FakeStaffScheduleGateway();
      await tester.pumpWidget(
        ProviderScope(
          retry: noRetry,
          overrides: [staffScheduleGatewayProvider.overrideWithValue(staff)],
          child: inApp(
            Material(
              child: SingleChildScrollView(
                child: OwnSchedule(employeeId: employeeId),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets(
      've su semana: qué días trabaja, cuándo libra y qué día es hoy',
      (tester) async {
        await pumpOwn(tester, 'e1');
        expect(find.text('TU HORARIO'), findsOneWidget);
        // Solo lo suyo, día a día: de lunes a domingo, con hoy (viernes 20) señalado.
        expect(find.text('Lunes 16'), findsOneWidget);
        expect(find.text('Hoy, viernes 20'), findsOneWidget);
        expect(find.text('Domingo 22'), findsOneWidget);
        expect(find.text('09:00 – 14:00 · 16:00 – 20:00'), findsNWidgets(4));
        expect(find.text('Vacaciones'), findsOneWidget);
        expect(find.text('Descanso'), findsNWidgets(2));
        // No lo cambia ella: se dice quién.
        expect(
          find.text(
            'Tu horario y tus ausencias los lleva quien administra el centro.',
          ),
          findsOneWidget,
        );

        // La semana que viene aún no tiene horario, y se vuelve a esta.
        await tester.tap(find.byTooltip('Semana siguiente'));
        await tester.pumpAndSettle();
        expect(staff.rosterWeeks.last, 1);
        expect(
          find.text('No tienes horario puesto en estos días.'),
          findsOneWidget,
        );
        expect(find.text('Descanso'), findsNothing);
        await tester.tap(find.widgetWithText(TextButton, 'Esta semana'));
        await tester.pumpAndSettle();
        expect(find.text('Hoy, viernes 20'), findsOneWidget);
      },
    );

    testWidgets('quien no tiene horario lo lee, en vez de siete descansos', (
      tester,
    ) async {
      // Rosa, de recepción, no tiene horario puesto.
      await pumpOwn(tester, 'e2');
      expect(
        find.text('No tienes horario puesto en estos días.'),
        findsOneWidget,
      );
      expect(find.text('Descanso'), findsNothing);
    });
  });

  group('el horario de una profesional', () {
    final monday = DateTime(2026, 11, 23);

    test(
      'uno propio tiene que trabajar algún día; el del centro siempre vale',
      () {
        expect(StaffPattern.center(from: monday).valid, isTrue);
        expect(
          StaffPattern(from: monday, cycleWeeks: 1, days: const {}).valid,
          isFalse,
        );
        expect(
          StaffPattern(
            from: monday,
            cycleWeeks: 1,
            days: const {(1, 1): 's1'},
          ).valid,
          isTrue,
        );
      },
    );

    test('dos horarios dicen lo mismo aunque empiecen en días distintos', () {
      final own = StaffPattern(
        from: monday,
        cycleWeeks: 2,
        days: const {(1, 1): 's1', (2, 1): 's2'},
      );
      expect(
        own.sameAs(
          StaffPattern(
            from: DateTime(2027),
            cycleWeeks: 2,
            days: const {(2, 1): 's2', (1, 1): 's1'},
          ),
        ),
        isTrue,
      );
      expect(own.sameAs(StaffPattern.center(from: monday)), isFalse);
      expect(
        own.sameAs(
          StaffPattern(
            from: monday,
            cycleWeeks: 2,
            days: const {(1, 1): 's1', (2, 1): 's1'},
          ),
        ),
        isFalse,
      );
      expect(own.sameAs(null), isFalse);
    });
  });

  group('la ficha de alguien del equipo', () {
    TeamMemberData data({
      String name = 'Ana',
      Set<TeamRole> roles = const {TeamRole.professional},
      String? email,
      String? documentType,
      String? documentNumber,
    }) => TeamMemberData(
      fullName: name,
      roles: roles,
      email: email,
      documentType: documentType,
      documentNumber: documentNumber,
      clinicalPermission: false,
      schedulingPermission: false,
      chargingPermission: false,
      active: true,
    );

    test('necesita nombre y hacer algo en el centro', () {
      expect(data().valid, isTrue);
      expect(data(name: '').valid, isFalse);
      expect(data(roles: const {}).valid, isFalse);
    });

    test(
      'quien administra necesita un correo; a las demás les basta que valga',
      () {
        const admin = {TeamRole.admin};
        expect(data(roles: admin).valid, isFalse);
        expect(data(roles: admin, email: 'ana@centro.pe').valid, isTrue);
        expect(data(email: 'ana').valid, isFalse);
      },
    );

    test('un número de documento va con su tipo', () {
      expect(data(documentNumber: '45678912').valid, isFalse);
      expect(
        data(documentType: 'DNI', documentNumber: '45678912').valid,
        isTrue,
      );
    });

    test('lo que lleva del centro es una sola cosa', () {
      expect(data().desk, isNull);
      expect(
        data(roles: const {TeamRole.professional, TeamRole.reception}).desk,
        TeamRole.reception,
      );
      expect(
        data(roles: const {TeamRole.admin}, email: 'ana@centro.pe').desk,
        TeamRole.admin,
      );
    });

    test(
      'el permiso de reservar aparte es solo para quien únicamente atiende',
      () {
        expect(data().onlyAttends, isTrue);
        expect(
          data(roles: const {TeamRole.professional, TeamRole.reception})
              .onlyAttends,
          isFalse,
        );
        expect(data(roles: const {TeamRole.reception}).onlyAttends, isFalse);
      },
    );
  });
}
