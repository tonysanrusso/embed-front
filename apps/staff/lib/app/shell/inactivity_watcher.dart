import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/widgets.dart';

/// Avisa cuando nadie usa la tablet durante [timeout].
///
/// Cuenta cualquier toque sobre su contenido y lo que se teclea: quien escribe unas notas
/// largas no toca la pantalla de la app, y no por eso se le bloquea a media frase. El
/// teclado abierto, sin escribir, no cuenta. Mientras [enabled] es `false` no cuenta nada.
///
/// Con la pantalla apagada la tablet duerme, y su temporizador se para con ella. Por eso, al
/// volver a la app, se mira la hora de verdad: si el plazo ya ha pasado, avisa en ese
/// momento, antes de que se vea nada de lo que había.
///
/// Con [lockOnScreenOff], además, avisa en cuanto la pantalla se apaga, sin esperar al
/// plazo.
class InactivityWatcher extends StatefulWidget {
  const InactivityWatcher({
    required this.timeout,
    required this.onTimeout,
    required this.enabled,
    required this.child,
    this.lockOnScreenOff = false,
    this.screenOff = const Stream.empty(),
    super.key,
  });

  /// Avisa también en cuanto la pantalla se apaga.
  final bool lockOnScreenOff;

  /// Cada vez que la pantalla se apaga.
  final Stream<void> screenOff;

  final Duration timeout;
  final VoidCallback onTimeout;
  final bool enabled;
  final Widget child;

  @override
  State<InactivityWatcher> createState() => _InactivityWatcherState();
}

class _InactivityWatcherState extends State<InactivityWatcher> {
  Timer? _timer;
  late final AppLifecycleListener _lifecycle;
  StreamSubscription<void>? _screen;

  /// El último toque o lo último tecleado, en hora de verdad.
  late DateTime _lastActivity;

  /// El texto del campo en el que está el cursor: cada cambio suyo es alguien escribiendo.
  TextEditingController? _typing;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_followCursor);
    _lifecycle = AppLifecycleListener(onResume: _catchUp);
    _screen = widget.screenOff.listen((_) => _screenWentOff());
    _restart();
  }

  /// El cursor ha cambiado de sitio: se atiende al campo en el que está ahora, si es uno.
  void _followCursor() {
    final field = FocusManager.instance.primaryFocus?.context
        ?.findAncestorStateOfType<EditableTextState>();
    final typing = field?.widget.controller;
    if (identical(typing, _typing)) {
      return;
    }
    _typing?.removeListener(_restart);
    _typing = typing?..addListener(_restart);
  }

  @override
  void didUpdateWidget(InactivityWatcher oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled != widget.enabled ||
        oldWidget.timeout != widget.timeout) {
      _restart();
    }
    if (oldWidget.screenOff != widget.screenOff) {
      _screen?.cancel();
      _screen = widget.screenOff.listen((_) => _screenWentOff());
    }
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_followCursor);
    _lifecycle.dispose();
    _screen?.cancel();
    _typing?.removeListener(_restart);
    _timer?.cancel();
    super.dispose();
  }

  void _restart() {
    _lastActivity = clock.now();
    _countDown(widget.timeout);
  }

  void _countDown(Duration left) {
    _timer?.cancel();
    _timer = widget.enabled ? Timer(left, widget.onTimeout) : null;
  }

  /// La pantalla se ha apagado: si así se quiere, no se espera al plazo.
  void _screenWentOff() {
    if (widget.enabled && widget.lockOnScreenOff) {
      _timer?.cancel();
      _timer = null;
      widget.onTimeout();
    }
  }

  /// De vuelta en la app: lo que quede del plazo se cuenta desde el último uso, no desde que
  /// se paró el temporizador.
  void _catchUp() {
    if (!widget.enabled) {
      return;
    }
    final left = widget.timeout - clock.now().difference(_lastActivity);
    if (left > Duration.zero) {
      _countDown(left);
    } else {
      _timer?.cancel();
      _timer = null;
      widget.onTimeout();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _restart(),
      child: widget.child,
    );
  }
}
