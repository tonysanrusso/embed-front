import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Un toque de atención: lo que envuelve se mueve un instante de lado a lado y se queda
/// quieto, como quien dice «aquí». Es corto y se apaga solo; no parpadea ni rebota.
///
/// Se mueve cada vez que [pulse] cambia a algo que no sea `null`. Si quien usa el
/// dispositivo ha pedido menos movimiento, no se mueve.
class Nudge extends StatefulWidget {
  const Nudge({
    required this.pulse,
    required this.child,
    this.onAppear = false,
    super.key,
  });

  /// Lo que hace que se mueva: al cambiar, y mientras no sea `null`.
  final Object? pulse;

  /// También se mueve al aparecer, si ya trae [pulse].
  final bool onAppear;
  final Widget child;

  /// Lo que dura.
  static const duration = Duration(milliseconds: 420);

  /// Cuánto se aparta de su sitio como mucho, en píxeles.
  static const reach = 7.0;

  /// Las veces que va y vuelve.
  static const _swings = 3;

  /// Dónde está en cada momento, de 0 a 1: va y vuelve cada vez menos.
  static double offsetAt(double t) =>
      math.sin(t * math.pi * _swings) *
      reach *
      (1 - Curves.easeOut.transform(t));

  @override
  State<Nudge> createState() => _NudgeState();
}

class _NudgeState extends State<Nudge> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: Nudge.duration,
  );

  @override
  void initState() {
    super.initState();
    if (widget.onAppear && widget.pulse != null) {
      // Con la pantalla ya pintada: antes no se sabe si se ha pedido menos movimiento.
      WidgetsBinding.instance.addPostFrameCallback((_) => _play());
    }
  }

  @override
  void didUpdateWidget(Nudge old) {
    super.didUpdateWidget(old);
    if (widget.pulse != null && widget.pulse != old.pulse) {
      _play();
    }
  }

  void _play() {
    if (!mounted || MediaQuery.disableAnimationsOf(context)) {
      return;
    }
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => Transform.translate(
        offset: Offset(
          _controller.isAnimating ? Nudge.offsetAt(_controller.value) : 0,
          0,
        ),
        child: child,
      ),
      child: widget.child,
    );
  }
}

/// Un campo de texto que, cuando pasa a tener algo mal, lo dice también con un toque de
/// atención, además de con su texto y su borde: no hay que ir buscando qué se ha puesto en
/// rojo.
///
/// No hay que decirle cuándo: lo ve en el propio campo, en su `errorText`. Con [attempt]
/// se vuelve a mover aunque el error sea el mismo: es para cuando se insiste en seguir sin
/// haberlo arreglado.
class FieldNudge extends StatelessWidget {
  const FieldNudge({required this.child, this.attempt, super.key});

  final TextField child;

  /// Cuántas veces se ha intentado seguir; al cambiar, si sigue mal, se mueve otra vez.
  final int? attempt;

  @override
  Widget build(BuildContext context) {
    final error = child.decoration?.errorText;
    return Nudge(pulse: error == null ? null : (error, attempt), child: child);
  }
}
