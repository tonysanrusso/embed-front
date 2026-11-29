import 'package:embed_staff/core/links/link_opener.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';
import 'package:embed_staff/features/reminders/application/reminders_ports.dart';
import 'package:embed_staff/features/reminders/domain/model/reminder.dart';
import 'package:embed_staff/features/reminders/domain/model/reminders_failure.dart';
import 'package:embed_staff/features/reminders/domain/port/reminders_gateway.dart';
import 'package:embed_staff/features/reminders/presentation/reminders_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:embed_shared/api/no_retry.dart';

import '../../support/app_harness.dart';

/// Las citas por llegar de un centro: mañana hay tres, una ya avisada y confirmada, y otra
/// de una clienta nueva a la que le faltan datos y debe el adelanto; el lunes, una; hoy y
/// los demás días, ninguna.
class FakeRemindersGateway implements RemindersGateway {
  static final day = DateTime(2026, 11, 20);

  /// Si se pone, lo siguiente que se haga falla con él.
  RemindersFailure? failure;

  /// Los días que se han pedido, y lo que se ha apuntado.
  final asked = <DateTime>[];
  final sent = <String>[];
  final confirmed = <String>[];
  final unconfirmed = <String>[];

  static Reminder _reminder(
    String id,
    String name,
    DateTime startsAt, {
    bool sent = false,
    bool confirmed = false,
    Set<ReminderPending> pending = const {},
  }) => Reminder(
    appointmentId: id,
    clientId: 'c$id',
    clientName: name,
    startsAt: startsAt,
    services: const ['Limpieza facial'],
    confirmed: confirmed,
    message: 'Hola, ${name.split(' ').first}. Te recordamos tu cita.',
    whatsappLink: Uri.parse('https://wa.me/5198765432$id?text=Hola'),
    sent: sent,
    sentAt: sent ? DateTime(2026, 11, 20, 17, 5) : null,
    pending: pending,
  );

  late final _days = <DateTime, List<Reminder>>{
    DateTime(2026, 11, 21): [
      _reminder(
        '1',
        'Ana Torres',
        DateTime(2026, 11, 21, 9, 30),
        sent: true,
        confirmed: true,
      ),
      _reminder('2', 'Luz Vega', DateTime(2026, 11, 21, 11)),
      _reminder(
        '3',
        'María Quispe',
        DateTime(2026, 11, 21, 16),
        pending: const {
          ReminderPending.firstVisit,
          ReminderPending.incompleteRecord,
          ReminderPending.unpaidDeposit,
        },
      ),
    ],
    DateTime(2026, 11, 23): [
      _reminder('4', 'Rosa Huamán', DateTime(2026, 11, 23, 10)),
    ],
  };

  void _failIfTold() {
    final failure = this.failure;
    if (failure != null) {
      this.failure = null;
      throw failure;
    }
  }

  void _change(String id, {bool? sent, bool? confirmed}) {
    for (final day in _days.keys.toList()) {
      _days[day] = [
        for (final reminder in _days[day]!)
          reminder.appointmentId == id
              ? _reminder(
                  reminder.appointmentId,
                  reminder.clientName,
                  reminder.startsAt,
                  sent: sent ?? reminder.sent,
                  confirmed: confirmed ?? reminder.confirmed,
                  pending: reminder.pending,
                )
              : reminder,
      ];
    }
  }

  @override
  Future<DateTime> today() async => day;

  @override
  Future<DayReminders> reminders(DateTime day) async {
    asked.add(day);
    return DayReminders(_days[day] ?? const []);
  }

  @override
  Future<void> markSent(String appointmentId) async {
    _failIfTold();
    sent.add(appointmentId);
    _change(appointmentId, sent: true);
  }

  @override
  Future<void> confirm(String appointmentId) async {
    _failIfTold();
    confirmed.add(appointmentId);
    _change(appointmentId, confirmed: true);
  }

  @override
  Future<void> unconfirm(String appointmentId) async {
    _failIfTold();
    unconfirmed.add(appointmentId);
    _change(appointmentId, confirmed: false);
  }
}

void main() {
  late FakeRemindersGateway gateway;

  /// Los enlaces que se han abierto, y si el dispositivo sabe abrirlos.
  final opened = <Uri>[];
  var canOpen = true;

  /// Lo que se ha pedido abrir fuera de la sección.
  final completing = <(String, String)>[];
  final charging = <(String, String)>[];

  /// Si la sección está a la vista.
  final active = ValueNotifier(true);

  Future<void> pumpReminders(WidgetTester tester) async {
    useTabletScreen(tester);
    await tester.pumpWidget(
      ProviderScope(
        retry: noRetry,
        overrides: [
          remindersGatewayProvider.overrideWithValue(gateway),
          linkOpenerProvider.overrideWithValue((link) async {
            if (canOpen) {
              opened.add(link);
            }
            return canOpen;
          }),
        ],
        child: inApp(
          Material(
            child: ValueListenableBuilder(
              valueListenable: active,
              builder: (context, shown, _) => RemindersScreen(
                active: shown,
                onCompleteData: (appointmentId, clientId) =>
                    completing.add((appointmentId, clientId)),
                onChargeDeposit: (appointmentId, clientName) =>
                    charging.add((appointmentId, clientName)),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  setUp(() {
    gateway = FakeRemindersGateway();
    opened.clear();
    completing.clear();
    charging.clear();
    canOpen = true;
    active.value = true;
  });

  testWidgets('empieza en mañana, con cada cita, su mensaje y en qué está', (
    tester,
  ) async {
    await pumpReminders(tester);
    expect(find.text('Preparar el día'), findsOneWidget);
    expect(
      tester
          .widget<OptionButton>(find.widgetWithText(OptionButton, 'Mañana'))
          .selected,
      isTrue,
    );
    expect(find.text('sábado, 21 de noviembre'), findsOneWidget);
    expect(gateway.asked, [DateTime(2026, 11, 21)]);
    expect(
      find.text('3 citas por llegar · 2 sin avisar · 1 con algo que resolver'),
      findsOneWidget,
    );
    expect(find.text('09:30'), findsOneWidget);
    expect(find.text('Ana Torres'), findsOneWidget);
    expect(find.text('Hola, Ana. Te recordamos tu cita.'), findsOneWidget);

    // El estado se lee como estado: si se le ha avisado y si ha dicho que viene.
    expect(find.text('Aviso enviado a las 17:05'), findsOneWidget);
    expect(find.text('Sin avisar'), findsNWidgets(2));
    expect(find.text('Confirmada'), findsOneWidget);
    expect(find.text('Sin confirmar'), findsNWidgets(2));
    // Con las etiquetas de estado de toda la app: lo avisado y lo confirmado, asegurado;
    // lo que aún no, en espera.
    expect(toneOf(tester, 'Aviso enviado a las 17:05'), StatusTone.info);
    expect(toneOf(tester, 'Sin avisar'), StatusTone.neutral);
    expect(toneOf(tester, 'Confirmada'), StatusTone.info);
    expect(toneOf(tester, 'Sin confirmar'), StatusTone.neutral);

    // Y los botones dicen lo que hacen. A la avisada y confirmada solo se le puede
    // volver a escribir.
    expect(
      find.widgetWithText(FilledButton, 'Enviar WhatsApp'),
      findsNWidgets(2),
    );
    expect(
      find.widgetWithText(OutlinedButton, 'Marcar confirmada'),
      findsNWidgets(2),
    );
    expect(
      find.widgetWithText(TextButton, 'Volver a abrir WhatsApp'),
      findsOneWidget,
    );
  });

  testWidgets(
    'lo que falta antes de que llegue se dice con el botón que lo resuelve',
    (tester) async {
      await pumpReminders(tester);
      // Solo la tercera es nueva, tiene la ficha a medias y debe el adelanto.
      expect(find.text('Primera visita'), findsOneWidget);
      expect(toneOf(tester, 'Primera visita'), StatusTone.highlight);
      expect(find.textContaining('A su ficha le faltan'), findsOneWidget);
      expect(
        find.text('El adelanto de la cita está sin pagar.'),
        findsOneWidget,
      );

      final complete = find.widgetWithText(OutlinedButton, 'Completar ficha');
      await tester.ensureVisible(complete);
      await tester.tap(complete);
      await tester.pumpAndSettle();
      expect(completing, [('3', 'c3')]);
      final charge = find.widgetWithText(OutlinedButton, 'Cobrar adelanto');
      await tester.ensureVisible(charge);
      await tester.tap(charge);
      await tester.pumpAndSettle();
      expect(charging, [('3', 'María Quispe')]);
    },
  );

  testWidgets(
    'hoy y mañana están a un toque, y con las flechas se va a otro día',
    (tester) async {
      await pumpReminders(tester);
      final next = find.byTooltip('El día siguiente');
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(find.text('domingo, 22 de noviembre'), findsOneWidget);
      expect(find.text('No hay citas por llegar ese día.'), findsOneWidget);
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(find.text('lunes, 23 de noviembre'), findsOneWidget);
      expect(find.text('Rosa Huamán'), findsOneWidget);
      expect(find.text('1 cita por llegar · 1 sin avisar'), findsOneWidget);

      // «Hoy» lleva a hoy, y de ahí no se va más atrás.
      await tester.tap(find.widgetWithText(OptionButton, 'Hoy'));
      await tester.pumpAndSettle();
      expect(find.text('viernes, 20 de noviembre'), findsOneWidget);
      expect(
        tester
            .widget<IconButton>(
              find.widgetWithIcon(IconButton, Icons.chevron_left),
            )
            .onPressed,
        isNull,
      );
      await tester.tap(find.widgetWithText(OptionButton, 'Mañana'));
      await tester.pumpAndSettle();
      expect(find.text('sábado, 21 de noviembre'), findsOneWidget);
    },
  );

  testWidgets('al enviar el WhatsApp se abre con su mensaje y queda avisada', (
    tester,
  ) async {
    await pumpReminders(tester);
    final send = find.widgetWithText(FilledButton, 'Enviar WhatsApp');
    final reopen = find.widgetWithText(TextButton, 'Volver a abrir WhatsApp');
    await tester.tap(send.first);
    await tester.pumpAndSettle();
    expect(opened.single.toString(), 'https://wa.me/51987654322?text=Hola');
    expect(gateway.sent, ['2']);
    expect(find.textContaining('· 1 sin avisar'), findsOneWidget);
    expect(find.text('Sin avisar'), findsOneWidget);
    expect(reopen, findsNWidgets(2));
    // Avisada, lo que toca es apuntar si confirma: pasa a ser el botón relleno.
    expect(
      find.widgetWithText(FilledButton, 'Marcar confirmada'),
      findsOneWidget,
    );

    // Volver a abrir uno enviado no lo vuelve a apuntar.
    await tester.tap(reopen.first);
    await tester.pumpAndSettle();
    expect(opened, hasLength(2));
    expect(gateway.sent, ['2']);

    // Si el dispositivo no puede abrir WhatsApp, se dice y no se apunta nada.
    canOpen = false;
    await tester.tap(send);
    await tester.pumpAndSettle();
    expect(gateway.sent, ['2']);
    expect(
      find.text('No se ha podido abrir WhatsApp en este dispositivo.'),
      findsOneWidget,
    );

    // Y si la cita ya no está para recordar, también.
    canOpen = true;
    gateway.failure = const RemindersFailure(
      RemindersFailureReason.appointmentGone,
    );
    await tester.tap(send);
    await tester.pumpAndSettle();
    expect(find.textContaining('ya no está para recordar'), findsOneWidget);
  });

  testWidgets('si la clienta responde que viene, se marca su cita', (
    tester,
  ) async {
    await pumpReminders(tester);
    await tester.tap(
      find.widgetWithText(OutlinedButton, 'Marcar confirmada').first,
    );
    await tester.pumpAndSettle();
    expect(gateway.confirmed, ['2']);
    expect(find.text('Confirmada'), findsNWidgets(2));
    expect(find.text('Sin confirmar'), findsOneWidget);
    // Confirmada, ya no se ofrece marcarla.
    expect(
      find.widgetWithText(OutlinedButton, 'Marcar confirmada'),
      findsOneWidget,
    );
  });

  testWidgets('si se confirmó por error, se quita la confirmación', (
    tester,
  ) async {
    await pumpReminders(tester);
    // Ana está confirmada: es la única que ofrece quitarlo.
    expect(find.text('Quitar confirmación'), findsOneWidget);

    await tester.tap(find.text('Quitar confirmación'));
    await tester.pumpAndSettle();

    expect(gateway.unconfirmed, ['1']);
    expect(find.text('Confirmada'), findsNothing);
    expect(find.text('Quitar confirmación'), findsNothing);
    // Y se puede volver a confirmar.
    expect(find.text('Marcar confirmada'), findsNWidgets(3));
  });

  testWidgets('al volver a la sección se vuelve a leer', (tester) async {
    active.value = false;
    await pumpReminders(tester);
    final reads = gateway.asked.length;
    active.value = true;
    await tester.pumpAndSettle();
    expect(gateway.asked.length, greaterThan(reads));
  });

  test('de un día se sabe cuántas faltan por avisar y cuántas tienen algo que resolver', () {
    Reminder reminder(
      String id, {
      required bool sent,
      Set<ReminderPending> pending = const {},
    }) => Reminder(
      appointmentId: id,
      clientId: 'c$id',
      clientName: 'Ana Torres',
      startsAt: DateTime(2026, 11, 21, 9),
      services: const [],
      confirmed: false,
      message: '',
      whatsappLink: Uri.parse('https://wa.me/51987654321'),
      sent: sent,
      sentAt: null,
      pending: pending,
    );
    expect(const DayReminders([]).unsent, 0);
    final day = DayReminders([
      reminder('a', sent: true),
      reminder('b', sent: false, pending: const {ReminderPending.firstVisit}),
      reminder(
        'c',
        sent: false,
        pending: const {
          ReminderPending.incompleteRecord,
          ReminderPending.unpaidDeposit,
        },
      ),
    ]);
    expect(day.unsent, 2);
    // Que sea su primera visita no es algo que resolver; dos cosas en una cita, una cita.
    expect(day.toSettle, 1);
  });
}

/// El tono de la etiqueta de estado con ese texto (la primera, si hay varias).
StatusTone toneOf(WidgetTester tester, String label) =>
    tester.widget<StatusTag>(find.widgetWithText(StatusTag, label).first).tone;
