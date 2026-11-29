import 'dart:async';

import 'package:clock/clock.dart';
import 'package:embed_staff/app/shell/inactivity_watcher.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late int locked;
  late StreamController<void> screen;

  Future<void> pumpWatched(
    WidgetTester tester, {
    bool enabled = true,
    bool lockOnScreenOff = false,
  }) => tester.pumpWidget(
    MaterialApp(
      home: InactivityWatcher(
        timeout: const Duration(minutes: 3),
        onTimeout: () => locked++,
        enabled: enabled,
        lockOnScreenOff: lockOnScreenOff,
        screenOff: screen.stream,
        child: const Scaffold(
          body: Column(children: [TextField(), Text('Agenda')]),
        ),
      ),
    ),
  );

  setUp(() {
    locked = 0;
    screen = StreamController<void>.broadcast();
  });
  tearDown(() => screen.close());

  group('al apagarse la pantalla', () {
    testWidgets('si el centro lo quiere, se bloquea en el momento', (
      tester,
    ) async {
      await pumpWatched(tester, lockOnScreenOff: true);
      screen.add(null);
      await tester.pump();
      expect(locked, 1);
      // Y no vuelve a avisar cuando por fin salta el plazo.
      await tester.pump(const Duration(minutes: 3));
      expect(locked, 1);
    });

    testWidgets('si no, espera a sus minutos', (tester) async {
      await pumpWatched(tester);
      screen.add(null);
      await tester.pump();
      expect(locked, 0);
      await tester.pump(const Duration(minutes: 3));
      expect(locked, 1);
    });

    testWidgets('mientras no cuenta, tampoco', (tester) async {
      // La tablet en manos de la clienta: leer un consentimiento lleva su tiempo.
      await pumpWatched(tester, enabled: false, lockOnScreenOff: true);
      screen.add(null);
      await tester.pump();
      expect(locked, 0);
    });
  });

  testWidgets('sin tocar la pantalla, avisa al cumplirse el plazo', (
    tester,
  ) async {
    await pumpWatched(tester);
    await tester.pump(const Duration(minutes: 2));
    expect(locked, 0);

    // Un toque en cualquier sitio vuelve a empezar la cuenta.
    await tester.tap(find.text('Agenda'));
    await tester.pump(const Duration(minutes: 2));
    expect(locked, 0);
    await tester.pump(const Duration(minutes: 1));
    expect(locked, 1);
  });

  group(
    'con la pantalla apagada la tablet duerme y su temporizador se para',
    () {
      // El reloj de la prueba solo se mueve a mano: así se ve lo que pasa mientras duerme.
      late DateTime now;
      setUp(() => now = DateTime(2026, 11, 24, 10));

      // Como lo hace Android: de primer plano a parada y vuelta, paso a paso.
      void moveThrough(WidgetTester tester, List<AppLifecycleState> states) {
        for (final state in states) {
          tester.binding.handleAppLifecycleStateChanged(state);
        }
      }

      void screenOff(WidgetTester tester, Duration asleep) {
        moveThrough(tester, const [
          AppLifecycleState.inactive,
          AppLifecycleState.hidden,
          AppLifecycleState.paused,
        ]);
        now = now.add(asleep);
      }

      void screenOn(WidgetTester tester) => moveThrough(tester, const [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]);

      testWidgets('si al volver el plazo ya ha pasado, avisa en ese momento', (
        tester,
      ) async {
        await withClock(Clock(() => now), () async {
          await pumpWatched(tester);
          screenOff(tester, const Duration(hours: 1));
          expect(locked, 0);

          screenOn(tester);
          expect(locked, 1);
          // Y no vuelve a avisar cuando por fin salta el temporizador.
          await tester.pump(const Duration(minutes: 3));
          expect(locked, 1);
        });
      });

      testWidgets('si aún no ha pasado, sigue contando lo que quedaba', (
        tester,
      ) async {
        await withClock(Clock(() => now), () async {
          await pumpWatched(tester);
          screenOff(tester, const Duration(minutes: 2));
          screenOn(tester);
          expect(locked, 0);

          // Quedaba un minuto desde el último toque, no los tres de nuevo.
          await tester.pump(const Duration(minutes: 1));
          expect(locked, 1);
        });
      });

      testWidgets('mientras no cuenta, al volver tampoco avisa', (
        tester,
      ) async {
        await withClock(Clock(() => now), () async {
          await pumpWatched(tester, enabled: false);
          screenOff(tester, const Duration(hours: 1));
          screenOn(tester);
          expect(locked, 0);
        });
      });
    },
  );

  testWidgets('mientras no cuenta, no avisa', (tester) async {
    await pumpWatched(tester, enabled: false);
    await tester.pump(const Duration(minutes: 10));
    expect(locked, 0);
  });

  testWidgets(
    'escribir con el teclado también es usar la tablet: no bloquea a media frase',
    (tester) async {
      await pumpWatched(tester);
      await tester.tap(find.byType(TextField));
      await tester.pump();

      // Unas notas largas: se teclea sin tocar la pantalla de la app.
      var notes = '';
      for (var minute = 0; minute < 8; minute++) {
        notes += 'Buena tolerancia. ';
        tester.testTextInput.enterText(notes);
        await tester.pump(const Duration(minutes: 1));
      }
      expect(locked, 0);

      // Al dejar de escribir, la cuenta sigue: el teclado abierto no la detiene.
      await tester.pump(const Duration(minutes: 3));
      expect(locked, 1);
    },
  );
}
