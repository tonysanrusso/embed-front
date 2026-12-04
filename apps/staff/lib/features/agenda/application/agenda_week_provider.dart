import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/agenda_week.dart';
import 'agenda_ports.dart';

/// La semana de la agenda que empieza ese lunes. El controlador de la agenda la da por
/// caducada cada vez que una cita cambia, aquí o en otra tablet: mientras se vuelve a
/// pedir se sigue viendo la que había.
final agendaWeekProvider = FutureProvider.autoDispose
    .family<AgendaWeek, DateTime>(
      (ref, monday) => ref.watch(agendaGatewayProvider).loadWeek(monday),
    );
