import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

/// Los trazos de una firma hecha en un [SignaturePad], y cómo sacarla como imagen.
class SignatureController extends ChangeNotifier {
  final _strokes = <List<Offset>>[];
  Size _size = Size.zero;

  /// El contacto que está trazando ahora; `null` si nadie toca el recuadro. Solo traza
  /// uno a la vez: si dos escribieran en el mismo trazo, saldría un garabato.
  int? _tracing;

  /// Ya se ha firmado con lápiz: desde entonces, lo que no es el lápiz es la mano apoyada
  /// y no escribe.
  bool _withPen = false;

  /// Todavía no se ha trazado nada.
  bool get isEmpty => _strokes.isEmpty;

  /// Cuántos trazos lleva la firma.
  @visibleForTesting
  int get strokeCount => _strokes.length;

  /// Borra la firma para hacerla otra vez, con el lápiz o con el dedo.
  void clear() {
    _tracing = null;
    _withPen = false;
    if (_strokes.isNotEmpty) {
      _strokes.clear();
      notifyListeners();
    }
  }

  /// La firma en PNG, en negro sobre blanco y al doble de tamaño del recuadro, para que se
  /// lea bien en el documento.
  Future<Uint8List> toPng() async {
    const scale = 2.0;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)
      ..drawRect(
        Offset.zero & (_size * scale),
        Paint()..color = AppColors.white,
      )
      ..scale(scale);
    _paintStrokes(canvas);
    final picture = recorder.endRecording();
    final image = await picture.toImage(
      (_size.width * scale).ceil(),
      (_size.height * scale).ceil(),
    );
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    picture.dispose();
    image.dispose();
    return bytes!.buffer.asUint8List();
  }

  /// Alguien toca el recuadro. [pen]: es el lápiz, no un dedo ni la mano.
  void _begin(int contact, Offset point, {required bool pen}) {
    if (pen && !_withPen) {
      // Empieza a firmar con el lápiz: si la mano ya estaba apoyada y trazando, eso que
      // llevaba no era firma.
      _withPen = true;
      if (_tracing != null) {
        _strokes.removeLast();
        _tracing = null;
      }
    }
    // La mano apoyada mientras se firma con el lápiz, o un segundo dedo: no escriben.
    if ((_withPen && !pen) || _tracing != null) {
      return;
    }
    _tracing = contact;
    _strokes.add([point]);
    notifyListeners();
  }

  void _extend(int contact, Offset point) {
    if (contact != _tracing) {
      return;
    }
    _strokes.last.add(point);
    notifyListeners();
  }

  /// Ese contacto se levanta: si era el que trazaba, el siguiente empieza otro trazo.
  void _end(int contact) {
    if (contact == _tracing) {
      _tracing = null;
    }
  }

  void _paintStrokes(Canvas canvas) {
    final ink = Paint()
      ..color = AppColors.ink
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (final stroke in _strokes) {
      if (stroke.length == 1) {
        // Un toque suelto: el punto de una i.
        canvas.drawPoints(ui.PointMode.points, stroke, ink);
        continue;
      }
      final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
      for (final point in stroke.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(path, ink);
    }
  }
}

/// El recuadro en el que la clienta firma, con el lápiz o con el dedo.
class SignaturePad extends StatelessWidget {
  const SignaturePad({
    required this.controller,
    required this.label,
    required this.hint,
    required this.height,
    required this.enabled,
    super.key,
  });

  final SignatureController controller;

  /// Cómo se anuncia el recuadro a quien usa un lector de pantalla.
  final String label;

  /// Lo que se lee dentro del recuadro mientras está vacío.
  final String hint;
  final double height;

  /// `false` mientras se guarda la firma: ya no se puede seguir trazando.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      child: SizedBox(
        height: height,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final size = constraints.biggest;
            controller._size = size;
            Offset inside(Offset point) => Offset(
              point.dx.clamp(0, size.width),
              point.dy.clamp(0, size.height),
            );
            return Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: enabled
                  ? (event) {
                      // Quien firma ya no está escribiendo: el teclado se recoge y la
                      // pantalla vuelve a su sitio.
                      FocusManager.instance.primaryFocus?.unfocus();
                      controller._begin(
                        event.pointer,
                        inside(event.localPosition),
                        pen:
                            event.kind == ui.PointerDeviceKind.stylus ||
                            event.kind == ui.PointerDeviceKind.invertedStylus,
                      );
                    }
                  : null,
              onPointerMove: enabled
                  ? (event) => controller._extend(
                      event.pointer,
                      inside(event.localPosition),
                    )
                  : null,
              // Se levante o lo corte el sistema, ese contacto ya no traza.
              onPointerUp: (event) => controller._end(event.pointer),
              onPointerCancel: (event) => controller._end(event.pointer),
              child: ListenableBuilder(
                listenable: controller,
                builder: (context, _) => CustomPaint(
                  painter: _SignaturePainter(controller),
                  child: controller.isEmpty
                      ? Align(
                          alignment: Alignment.bottomLeft,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                            child: Text(
                              hint,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        )
                      : const SizedBox.expand(),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SignaturePainter extends CustomPainter {
  _SignaturePainter(this._controller) : super(repaint: _controller);

  static const _radius = Radius.circular(24);

  final SignatureController _controller;

  @override
  void paint(Canvas canvas, Size size) {
    final box = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(1),
      _radius,
    );
    canvas.drawRRect(box, Paint()..color = AppColors.white);
    _paintDashes(canvas, Path()..addRRect(box));
    _controller._paintStrokes(canvas);
  }

  /// Borde discontinuo: dice «aquí se escribe» sin parecer un campo de texto.
  void _paintDashes(Canvas canvas, Path outline) {
    const dash = 8.0;
    const gap = 6.0;
    final paint = Paint()
      ..color = AppColors.inkMuted
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    for (final metric in outline.computeMetrics()) {
      for (var at = 0.0; at < metric.length; at += dash + gap) {
        canvas.drawPath(metric.extractPath(at, at + dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_SignaturePainter oldDelegate) =>
      oldDelegate._controller != _controller;
}
