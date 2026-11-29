import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'photo_capture.dart';

/// Hace una foto y devuelve la imagen, o `null` si se sale sin hacerla.
typedef TakePhoto = Future<Uint8List?> Function();

/// Envuelve una pantalla que necesita hacer fotos: le da con qué pedirlas y, mientras se
/// hace una, pinta la cámara encima, a pantalla completa.
///
/// La cámara va dentro de la pantalla y no en una ruta aparte: así el bloqueo de la sesión
/// también la tapa.
class CaptureHost extends ConsumerStatefulWidget {
  const CaptureHost({required this.builder, super.key});

  final Widget Function(BuildContext context, TakePhoto takePhoto) builder;

  @override
  ConsumerState<CaptureHost> createState() => _CaptureHostState();
}

class _CaptureHostState extends ConsumerState<CaptureHost> {
  /// La foto que se está esperando; `null` si la cámara está cerrada.
  Completer<Uint8List?>? _pending;

  @override
  void dispose() {
    // Si la pantalla se cierra con la cámara abierta, quien esperaba la foto no se queda
    // colgado.
    _resolve(null);
    super.dispose();
  }

  Future<Uint8List?> _takePhoto() {
    final pending = _pending;
    if (pending != null) {
      return pending.future;
    }
    final opened = Completer<Uint8List?>();
    setState(() => _pending = opened);
    return opened.future;
  }

  void _resolve(Uint8List? photo) {
    final pending = _pending;
    if (pending == null) {
      return;
    }
    _pending = null;
    pending.complete(photo);
  }

  void _close(Uint8List? photo) {
    setState(() => _resolve(photo));
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.builder(context, _takePhoto),
        if (_pending != null)
          Positioned.fill(
            child: ref.watch(photoCaptureProvider)(
              onTaken: _close,
              onCancel: () => _close(null),
            ),
          ),
      ],
    );
  }
}
