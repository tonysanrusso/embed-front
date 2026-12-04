import 'package:embed_staff/core/links/link_opener.dart';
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
    expect(find.text('Mañana · sábado, 21 de noviembre'), findsOneWidget);
    expect(gateway.asked, [DateTime(2026, 11, 21)]);
    // Cómo va el día, en cifras: las tres por llegar, y lo que queda por hacer.
    expect(statOf(tester, 'Por llegar'), '3');
    expect(statOf(tester, 'Sin avisar'), '2');
    expect(statOf(tester, 'Sin confirmar'), '2');
    expect(statOf(tester, 'Por resolver'), '1');
    expect(find.text('09:30'), findsOneWidget);
    expect(find.text('Ana Torres'), findsOneWidget);
    expect(find.text('Hola, Ana. Te recordamos tu cita.'), findsOneWidget);

    // El estado se lee como estado: si se le ha avisado y si ha dicho que viene.
    expect(tag('Aviso enviado a las 17:05'), findsOneWidget);
    expect(tag('Sin avisar'), findsNWidgets(2));
    expect(tag('Confirmada'), findsOneWidget);
    expect(tag('Sin confirmar'), findsNWidgets(2));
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

  testWidgets('cada cifra deja a la vista solo sus citas', (tester) async {
    await pumpReminders(tester);

    await tester.tap(find.text('Por resolver'));
    await tester.pumpAndSettle();
    expect(find.text('María Quispe'), findsOneWidget);
    expect(find.text('Ana Torres'), findsNothing);
    expect(find.text('Luz Vega'), findsNothing);

    await tester.tap(find.text('Sin avisar').first);
    await tester.pumpAndSettle();
    expect(find.text('Luz Vega'), findsOneWidget);
    expect(find.text('María Quispe'), findsOneWidget);
    expect(find.text('Ana Torres'), findsNothing);

    // Lo que se hace con una la saca de su cifra, y se sigue con las demás.
    await tester.tap(
      find.widgetWithText(FilledButton, 'Enviar WhatsApp').first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Luz Vega'), findsNothing);
    expect(statOf(tester, 'Sin avisar'), '1');
    await tester.tap(find.widgetWithText(FilledButton, 'Enviar WhatsApp'));
    await tester.pumpAndSettle();
    // Sin ninguna así, se dice; no queda la lista en blanco.
    expect(statOf(tester, 'Sin avisar'), '0');
    expect(
      find.text('Ninguna así: en eso está todo en orden.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Por llegar'));
    await tester.pumpAndSettle();
    expect(find.text('Ana Torres'), findsOneWidget);
    expect(find.text('Luz Vega'), findsOneWidget);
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
      await tester.pumpAndSettle();
      await tester.tap(complete);
      await tester.pumpAndSettle();
      expect(completing, [('3', 'c3')]);
      final charge = find.widgetWithText(OutlinedButton, 'Cobrar adelanto');
      await tester.ensureVisible(charge);
      await tester.pumpAndSettle();
      await tester.tap(charge);
      await tester.pumpAndSettle();
      expect(charging, [('3', 'María Quispe')]);
    },
  );

  testWidgets('cada día de las dos semanas que vienen está a un toque', (
    tester,
  ) async {
    await pumpReminders(tester);
    // De hoy, viernes 20, al viernes 4: quince días.
    expect(find.text('HOY'), findsOneWidget);
    expect(find.bySemanticsLabel('viernes, 4 de diciembre'), findsOneWidget);
    expect(find.bySemanticsLabel('sábado, 5 de diciembre'), findsNothing);

    await tester.tap(find.bySemanticsLabel('domingo, 22 de noviembre'));
    await tester.pumpAndSettle();
    expect(find.text('domingo, 22 de noviembre'), findsOneWidget);
    expect(find.text('No hay citas por llegar ese día'), findsOneWidget);
    // Sin citas no hay cifras que enseñar.
    expect(find.text('Por llegar'), findsNothing);

    await tester.tap(find.bySemanticsLabel('lunes, 23 de noviembre'));
    await tester.pumpAndSettle();
    expect(find.text('lunes, 23 de noviembre'), findsOneWidget);
    expect(find.text('Rosa Huamán'), findsOneWidget);
    expect(statOf(tester, 'Por llegar'), '1');

    await tester.tap(find.text('HOY'));
    await tester.pumpAndSettle();
    expect(find.text('Hoy · viernes, 20 de noviembre'), findsOneWidget);
    expect(gateway.asked.last, DateTime(2026, 11, 20));
  });

  testWidgets('al cambiar de día se vuelven a ver todas sus citas', (
    tester,
  ) async {
    await pumpReminders(tester);
    await tester.tap(find.text('Por resolver'));
    await tester.pumpAndSettle();
    expect(find.text('Ana Torres'), findsNothing);

    await tester.tap(find.bySemanticsLabel('lunes, 23 de noviembre'));
    await tester.pumpAndSettle();
    // La del lunes no tiene nada que resolver, y sale.
    expect(find.text('Rosa Huamán'), findsOneWidget);
  });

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
    expect(statOf(tester, 'Sin avisar'), '1');
    expect(tag('Sin avisar'), findsOneWidget);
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

    // Si el dispositivo no puede abrir WhatsApp, se dice en su cita y no se apunta nada.
    canOpen = false;
    await tester.ensureVisible(send);
    await tester.pumpAndSettle();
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
    await tester.ensureVisible(send);
    await tester.pumpAndSettle();
    await tester.tap(send);
    await tester.pumpAndSettle();
    expect(find.textContaining('ya no está para recordar'), findsOneWidget);
    // Lo anterior ya no se dice: es otro intento.
    expect(
      find.text('No se ha podido abrir WhatsApp en este dispositivo.'),
      findsNothing,
    );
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
    expect(tag('Confirmada'), findsNWidgets(2));
    expect(tag('Sin confirmar'), findsOneWidget);
    expect(statOf(tester, 'Sin confirmar'), '1');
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
    expect(tag('Confirmada'), findsNothing);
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

  test('de un día se sabe cuántas piden cada cosa, y cuáles son', () {
    Reminder reminder(
      String id, {
      required bool sent,
      bool confirmed = false,
      Set<ReminderPending> pending = const {},
    }) => Reminder(
      appointmentId: id,
      clientId: 'c$id',
      clientName: 'Ana Torres',
      startsAt: DateTime(2026, 11, 21, 9),
      services: const [],
      confirmed: confirmed,
      message: '',
      whatsappLink: Uri.parse('https://wa.me/51987654321'),
      sent: sent,
      sentAt: null,
      pending: pending,
    );
    expect(const DayReminders([]).count(ReminderFilter.unsent), 0);
    final day = DayReminders([
      reminder('a', sent: true, confirmed: true),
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
    expect(day.count(ReminderFilter.all), 3);
    expect(day.count(ReminderFilter.unsent), 2);
    expect(day.count(ReminderFilter.unconfirmed), 2);
    // Que sea su primera visita no es algo que resolver; dos cosas en una cita, una cita.
    expect(day.count(ReminderFilter.toSettle), 1);
    expect(day.only(ReminderFilter.toSettle).single.appointmentId, 'c');
    // Por hora, como llegan.
    expect(day.only(ReminderFilter.unsent).map((one) => one.appointmentId), [
      'b',
      'c',
    ]);
  });
}

/// La etiqueta de estado con ese texto: el mismo texto puede ser también el rótulo de una
/// cifra del día.
Finder tag(String label) => find.widgetWithText(StatusTag, label);

/// La cifra del día con ese rótulo, que es la que lleva su número al lado.
String statOf(WidgetTester tester, String label) => tester
    .widget<Text>(
      find
          .descendant(
            of: find
                .ancestor(
                  of: find.text(label).first,
                  matching: find.byType(InkWell),
                )
                .first,
            matching: find.byType(Text),
          )
          .first,
    )
    .data!;

/// El tono de la etiqueta de estado con ese texto (la primera, si hay varias).
StatusTone toneOf(WidgetTester tester, String label) =>
    tester.widget<StatusTag>(find.widgetWithText(StatusTag, label).first).tone;
