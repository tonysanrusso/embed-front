import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Construye la vista con la que se hace una foto dentro de la app. Ocupa toda la pantalla
/// hasta que se hace la foto ([onTaken], con la imagen en JPEG) o se sale ([onCancel]).
///
/// La foto no pasa por la galería ni se queda en la tablet: quien la pide la envía a donde
/// corresponda y nada más.
typedef PhotoCaptureBuilder = Widget Function({
  required ValueChanged<Uint8List> onTaken,
  required VoidCallback onCancel,
});

// La cámara de verdad se enlaza en la raíz de composición (lib/app/composition.dart); los
// tests ponen una de mentira.
final photoCaptureProvider = Provider<PhotoCaptureBuilder>(
  (ref) => throw UnimplementedError('photoCaptureProvider sin implementación'),
);
