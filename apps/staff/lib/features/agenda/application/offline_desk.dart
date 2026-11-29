import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/agenda_failure.dart';
import '../domain/model/offline_action.dart';
import 'agenda_ports.dart';

/// Cómo está la tablet respecto a la conexión.
class OfflineState {
  const OfflineState({
    this.offline = false,
    this.pending = const [],
    this.report = const [],
  });

  /// La última vez que se preguntó al servidor, no respondió.
  final bool offline;

  /// Lo apuntado sin conexión que espera a enviarse, en el orden en que ocurrió.
  final List<OfflineAction> pending;

  /// Lo que pasó con lo último que se envió; vacío si no hay nada que contar.
  final List<OfflineOutcome> report;

  /// De lo último enviado, lo que no se pudo aplicar.
  List<OfflineOutcome> get rejected => [
    for (final outcome in report)
      if (!outcome.applied) outcome,
  ];
}

// No se descarta al dejar de mirarlo: lo apuntado sin conexión tiene que seguir ahí aunque
// se cambie de sección.
final offlineDeskProvider = NotifierProvider<OfflineDesk, OfflineState>(
  OfflineDesk.new,
);

/// Lleva lo que se apunta sin conexión: lo guarda en la tablet, y al volver la conexión lo
/// envía y cuenta qué ha pasado.
class OfflineDesk extends Notifier<OfflineState> {
  static final _random = Random.secure();

  @override
  OfflineState build() => const OfflineState();

  /// Un identificador nuevo para algo que se apunta (UUID de la versión 4).
  static String newId() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = [
      for (final byte in bytes) byte.toRadixString(16).padLeft(2, '0'),
    ].join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }

  /// Recupera lo que quedó por enviar de una vez anterior: la app pudo cerrarse sin red.
  Future<void> restore() async {
    final stored = await ref.read(offlineOutboxProvider).read();
    if (ref.mounted && stored.isNotEmpty && state.pending.isEmpty) {
      state = OfflineState(
        offline: state.offline,
        pending: stored,
        report: state.report,
      );
    }
  }

  /// El servidor no ha respondido.
  void lost() {
    if (!state.offline) {
      state = OfflineState(offline: true, pending: state.pending);
    }
  }

  /// Apunta algo que se ha hecho sin conexión, y lo guarda.
  Future<void> queue(OfflineAction action) async {
    final pending = [...state.pending, action];
    state = OfflineState(offline: true, pending: pending);
    await ref.read(offlineOutboxProvider).write(pending);
  }

  /// El servidor ha vuelto a responder: envía lo apuntado y cuenta qué ha pasado. Si el
  /// envío falla, lo apuntado sigue ahí para la próxima vez. Devuelve si ha enviado algo.
  Future<bool> recovered() async {
    final pending = state.pending;
    if (pending.isEmpty) {
      if (state.offline) {
        state = OfflineState(report: state.report);
      }
      return false;
    }
    try {
      final report = await ref.read(agendaGatewayProvider).syncOffline(pending);
      await ref.read(offlineOutboxProvider).write(const []);
      if (ref.mounted) {
        state = OfflineState(report: report);
      }
      return true;
    } on AgendaFailure {
      return false;
    }
  }

  /// Ya se ha leído lo que pasó con lo enviado.
  void dismissReport() =>
      state = OfflineState(offline: state.offline, pending: state.pending);
}
