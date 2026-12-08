import 'package:embed_staff/features/cash/application/cash_ports.dart';
import 'package:embed_staff/features/cash/domain/model/appointment_ending.dart';
import 'package:embed_staff/features/cash/domain/model/cash_failure.dart';
import 'package:embed_staff/features/cash/domain/model/deposit.dart';
import 'package:embed_staff/features/cash/presentation/deposit_outcome_flow.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:embed_shared/api/no_retry.dart';

import '../../support/app_harness.dart';
import 'support/cash_fakes.dart';

/// Qué pasa con el adelanto de una cita que se acaba de cancelar.
void main() {
  setUpAll(loadAppFonts);

  late FakeCashGateway gateway;
  late int closed;

  Future<void> pumpDeposit(
    WidgetTester tester, {
    required bool canRefund,
    String appointmentId = 'cita-ana',
    DepositState? state,
    AppointmentEnding ending = AppointmentEnding.cancelledByClient,
  }) async {
    useTabletScreen(tester);
    gateway = FakeCashGateway();
    if (state != null) {
      gateway.deposits['cita-ana'] = Deposit(
        id: 'adelanto-ana',
        amount: 30,
        currency: 'PEN',
        state: state,
      );
    }
    closed = 0;
    await tester.pumpWidget(
      ProviderScope(
        retry: noRetry,
        overrides: [cashGatewayProvider.overrideWithValue(gateway)],
        child: inApp(
          Scaffold(
            body: DepositOutcomeFlow(
              appointmentId: appointmentId,
              about: 'Ana Torres',
              ending: ending,
              canRefund: canRefund,
              onClose: () => closed++,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  bool enabled(WidgetTester tester, String label) =>
      tester
          .widget<OutlinedButton>(find.widgetWithText(OutlinedButton, label))
          .onPressed !=
      null;

  testWidgets(
    'recepción lo deja como saldo a favor; devolverlo no se le ofrece',
    (tester) async {
      await pumpDeposit(tester, canRefund: false);

      expect(find.text('Tenía pagado un adelanto de S/ 30.00'), findsOneWidget);
      expect(
        find.text('Canceló la cita. ¿Qué hacemos con él?'),
        findsOneWidget,
      );
      expect(find.text('O DEVOLVÉRSELO CON'), findsNothing);
      expect(
        find.text('Devolverlo en dinero es cosa de administración.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Dejarlo como saldo a favor'));
      await tester.pumpAndSettle();

      expect(gateway.resolutions.single, (
        depositId: 'adelanto-ana',
        methodId: null,
        toCredit: true,
      ));
      expect(
        find.text('Su adelanto de S/ 30.00 queda como saldo a favor.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Listo'));
      expect(closed, 1);
    },
  );

  testWidgets('una administradora lo devuelve con el método que elija', (
    tester,
  ) async {
    await pumpDeposit(tester, canRefund: true);

    // Sin decir con qué, no se devuelve.
    expect(enabled(tester, 'Devolver S/ 30.00'), isFalse);
    await tester.tap(find.text('Yape'));
    await tester.pump();
    await tester.tap(find.text('Devolver S/ 30.00'));
    await tester.pumpAndSettle();

    expect(gateway.resolutions.single, (
      depositId: 'adelanto-ana',
      methodId: FakeCashGateway.yapeId,
      toCredit: false,
    ));
    expect(
      find.text('Su adelanto de S/ 30.00 se ha devuelto.'),
      findsOneWidget,
    );
  });

  for (final (ending, said) in [
    (
      AppointmentEnding.cancelledByCenter,
      'La cita la canceló el centro. ¿Qué hacemos con él?',
    ),
    (
      AppointmentEnding.notPerformed,
      'Vino, pero no se le hizo nada. ¿Qué hacemos con él?',
    ),
    (
      AppointmentEnding.noShow,
      'No se presentó a la cita. ¿Qué hacemos con él?',
    ),
  ]) {
    testWidgets('antes de preguntar dice por qué no se hizo la cita: $said', (
      tester,
    ) async {
      await pumpDeposit(tester, canRefund: false, ending: ending);

      expect(find.text(said), findsOneWidget);
      expect(find.text('Dejarlo como saldo a favor'), findsOneWidget);
    });
  }

  testWidgets('si canceló tarde, solo se dice que se ha retenido', (
    tester,
  ) async {
    await pumpDeposit(tester, canRefund: true, state: DepositState.retained);

    expect(
      find.text(
        'Su adelanto de S/ 30.00 se ha retenido, según las reglas del centro.',
      ),
      findsOneWidget,
    );
    expect(find.text('Dejarlo como saldo a favor'), findsNothing);
    expect(find.text('Listo'), findsOneWidget);
  });

  testWidgets('si las reglas lo pasan a saldo, se dice', (tester) async {
    await pumpDeposit(tester, canRefund: false, state: DepositState.credited);

    expect(
      find.text('Su adelanto de S/ 30.00 queda como saldo a favor.'),
      findsOneWidget,
    );
    expect(gateway.resolutions, isEmpty);
  });

  testWidgets('una cita sin adelanto cobrado no tiene nada que resolver', (
    tester,
  ) async {
    await pumpDeposit(tester, canRefund: true, appointmentId: 'cita-otra');

    expect(find.text('No hay ningún adelanto que resolver.'), findsOneWidget);
  });

  testWidgets('si no se puede resolver, lo dice y se puede reintentar', (
    tester,
  ) async {
    await pumpDeposit(tester, canRefund: false);
    gateway.failure = const CashFailure(CashFailureReason.unreachable);

    await tester.tap(find.text('Dejarlo como saldo a favor'));
    await tester.pumpAndSettle();
    expect(gateway.resolutions, isEmpty);
    expect(find.text('Dejarlo como saldo a favor'), findsOneWidget);

    await tester.tap(find.text('Dejarlo como saldo a favor'));
    await tester.pumpAndSettle();
    expect(gateway.resolutions, hasLength(1));
  });
}
