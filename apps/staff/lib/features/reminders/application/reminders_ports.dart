import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/reminder.dart';
import '../domain/port/reminders_gateway.dart';

// Puerto de los recordatorios. Quién lo implementa se decide en la raíz de composición
// (lib/app/composition.dart), y los tests ponen su doble.

final remindersGatewayProvider = Provider<RemindersGateway>(
  (ref) =>
      throw UnimplementedError('remindersGatewayProvider sin implementación'),
);

/// Qué día es hoy en la sede.
final remindersTodayProvider = FutureProvider.autoDispose<DateTime>(
  (ref) => ref.watch(remindersGatewayProvider).today(),
);

/// Los recordatorios de un día.
final dayRemindersProvider = FutureProvider.autoDispose
    .family<DayReminders, DateTime>(
      (ref, day) => ref.watch(remindersGatewayProvider).reminders(day),
    );
