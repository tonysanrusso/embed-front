import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Pinta, para leerlo, un documento PDF que ya está en memoria.
typedef PdfViewBuilder = Widget Function(Uint8List bytes);

// Quién pinta los PDF se decide en la raíz de composición (lib/app/composition.dart), y los
// tests ponen su doble: el motor de verdad es el del dispositivo.
final pdfViewProvider = Provider<PdfViewBuilder>(
  (ref) => throw UnimplementedError('pdfViewProvider sin implementación'),
);
