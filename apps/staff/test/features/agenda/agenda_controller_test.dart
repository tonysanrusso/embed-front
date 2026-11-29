import 'package:embed_staff/features/agenda/application/agenda_controller.dart';
import 'package:embed_staff/features/agenda/application/agenda_ports.dart';
import 'package:embed_staff/features/agenda/application/agenda_state.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_entry.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_entry_state.dart';
import 'package:embed_staff/features/agenda/domain/model/agenda_failure.dart';
import 'package:embed_staff/features/agenda/domain/model/branch_moment.dart';
import 'package:embed_staff/features/agenda/domain/model/minute_span.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:embed_shared/api/no_retry.dart';

import 'support/agenda_fakes.dart';

void main() {
  late FakeAgendaGateway gateway;
  late ProviderContainer container;

  Future<AgendaController> start({AgendaFailure? failure}) async {
    gateway = FakeAgendaGateway()..failure = failure;
    container = ProviderContainer(
      retry: noRetry,
      overrides: [
        agendaGatewayProvider.overrideWithValue(gateway),
        offlineOutboxProvider.overrideWithValue(FakeOfflineOutbox()),
      ],
    );
    addTearDown(container.dispose);
    container.listen(agendaControllerProvider, (_, _) {});
    await pumpEventQueue();
    return container.read(agendaControllerProvider.notifier);
  }

  AgendaState state() => container.read(agendaControllerProvider);

  final thursday = DateTime.utc(2026, 11, 19);
  final tuesday = DateTime.utc(2026, 11, 17);

  test(
    'arranca en el día de hoy de la sede, con su agenda y su hora',
    () async {
      await start();

      expect(state().day, wednesday);
      expect(state().showingToday, isTrue);
      expect(state().nowMinute, 10 * 60 + 40);
      expect(state().loading, isFalse);
      expect(state().schedule?.columns, hasLength(2));
    },
  );

  test('se pasa de un día a otro y se vuelve a hoy', () async {
    final controller = await start();

    await controller.showNextDay();
    expect(state().day, thursday);
    expect(state().showingToday, isFalse);

    await controller.showPreviousDay();
    await controller.showPreviousDay();
    expect(state().day, tuesday);

    await controller.showToday();
    expect(state().day, wednesday);
    expect(gateway.loadedDays, [
      wednesday,
      thursday,
      wednesday,
      tuesday,
      wednesday,
    ]);
  });

  test('al cambiar de mes sigue contando días', () async {
    final controller = await start();
    gateway.moment = BranchMoment(
      day: DateTime.utc(2026, 11, 30),
      minuteOfDay: 600,
    );
    await controller.refresh();
    await controller.showToday();

    await controller.showNextDay();

    expect(state().day, DateTime.utc(2026, 12, 1));
  });

  test(
    'ponerse al día no recarga si nada ha cambiado, pero mueve la hora',
    () async {
      final controller = await start();
      await controller.refresh();

      gateway.moment = BranchMoment(day: wednesday, minuteOfDay: 10 * 60 + 41);
      await controller.refresh();

      expect(gateway.loadedDays, [wednesday]);
      expect(state().nowMinute, 10 * 60 + 41);
    },
  );

  test('si otra tablet cambia una cita, el día se recarga solo', () async {
    final controller = await start();
    await controller.refresh();

    gateway
      ..changedElsewhere = true
      ..extraEntries.add(
        const AgendaEntry(
          appointmentId: 'cita-nueva',
          lineId: 'linea-nueva',
          span: MinuteSpan(13 * 60, 14 * 60),
          serviceName: 'Manicura',
          clientName: 'Lucero Vega',
          state: AgendaEntryState.booked,
        ),
      );
    await controller.refresh();

    expect(gateway.loadedDays, [wednesday, wednesday]);
    expect(
      state().schedule?.columns.first.entries.map((e) => e.clientName),
      contains('Lucero Vega'),
    );
  });

  test('si el día no se puede cargar lo dice, y se puede reintentar', () async {
    final controller = await start(
      failure: const AgendaFailure(AgendaFailureReason.unreachable),
    );

    expect(state().failure?.reason, AgendaFailureReason.unreachable);
    expect(state().schedule, isNull);

    await controller.retry();

    expect(state().failure, isNull);
    expect(state().schedule, isNotNull);
  });
}
