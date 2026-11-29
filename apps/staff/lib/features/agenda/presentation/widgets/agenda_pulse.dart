import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/agenda_controller.dart';

/// Mientras está a la vista, pregunta al servidor cada pocos segundos si ha cambiado alguna
/// cita, para que lo que se ve se ponga al día solo. Lo llevan la agenda y «Mi día».
class AgendaPulse extends ConsumerStatefulWidget {
  const AgendaPulse({required this.active, required this.child, super.key});

  /// La pantalla está a la vista y con sesión. Mientras no, deja de consultar al servidor.
  final bool active;
  final Widget child;

  @override
  ConsumerState<AgendaPulse> createState() => _AgendaPulseState();
}

class _AgendaPulseState extends ConsumerState<AgendaPulse> {
  // Cada cuánto se pregunta al servidor si ha cambiado alguna cita.
  static const _refreshEvery = Duration(seconds: 10);

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _schedule();
  }

  @override
  void didUpdateWidget(AgendaPulse oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active) {
      _schedule();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _schedule() {
    _timer?.cancel();
    _timer = widget.active
        ? Timer.periodic(
            _refreshEvery,
            (_) => ref.read(agendaControllerProvider.notifier).refresh(),
          )
        : null;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
