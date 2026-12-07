import '../domain/model/earlier_note.dart';

import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/agenda_day.dart';
import '../domain/model/photo_moment.dart';
import '../domain/model/session_note.dart';
import '../domain/model/skip_reason.dart';
import '../domain/model/visit_flow.dart';
import '../domain/model/visit_step.dart';
import 'agenda_ports.dart';

/// Los pasos del flujo de una cita cuya clienta ya ha llegado, mientras su detalle está
/// abierto. El controlador de la agenda los da por caducados cada vez que la cita cambia.
final visitFlowProvider = FutureProvider.autoDispose.family<VisitFlow, String>(
  (ref, appointmentId) => ref.watch(agendaGatewayProvider).flow(appointmentId),
);

/// El día de hoy en la sede, con los pasos de las citas en las que trabaja quien tiene la
/// sesión: de ahí sale «Mi día». El controlador de la agenda lo da por caducado cada vez
/// que una cita cambia y cuando cambia el día.
final myDaySourceProvider =
    FutureProvider.autoDispose<
      ({DateTime today, AgendaDay day, Map<String, VisitFlow> flows})
    >((ref) async {
      final gateway = ref.watch(agendaGatewayProvider);
      final today = (await gateway.now()).day;
      final (day, flows) = await (
        gateway.loadDay(today),
        gateway.myFlows(today),
      ).wait;
      return (today: today, day: day, flows: flows);
    });

/// Las notas de sesión que quien tiene la sesión dejó sin escribir en días anteriores:
/// «Mi día» es de hoy, y una nota olvidada ayer no debe perderse de vista. Caduca a la vez
/// que «Mi día».
final earlierNotesProvider = FutureProvider.autoDispose<List<EarlierNote>>(
  (ref) => ref.watch(agendaGatewayProvider).earlierNotes(),
);

/// El servicio de una cita cuya nota de sesión se está escribiendo.
typedef SessionNoteKey = ({String appointmentId, String lineId});

/// La plantilla de notas de un servicio y lo que ya tenga guardado, mientras se escribe.
final sessionNoteProvider = FutureProvider.autoDispose
    .family<SessionNote, SessionNoteKey>(
      (ref, key) =>
          ref.watch(sessionGatewayProvider).note(key.appointmentId, key.lineId),
    );

/// Las fotos de un momento de la sesión de un servicio.
typedef SessionPhotosKey = ({
  String appointmentId,
  String lineId,
  PhotoMoment moment,
});

/// Las fotos que esa sesión ya tenía guardadas al abrir su pantalla: las de un rato antes,
/// o las que hizo otra persona. Las que se hacen después las lleva la propia pantalla.
final savedSessionPhotosProvider = FutureProvider.autoDispose
    .family<List<Uint8List>, SessionPhotosKey>(
      (ref, key) => ref
          .watch(sessionGatewayProvider)
          .savedPhotos(key.appointmentId, key.lineId, moment: key.moment),
    );

/// Los motivos que el centro ofrece para omitir un paso de ese tipo.
final skipReasonsProvider = FutureProvider.autoDispose
    .family<List<SkipReason>, VisitStepKind>(
      (ref, kind) => ref.watch(agendaGatewayProvider).skipReasons(kind),
    );
