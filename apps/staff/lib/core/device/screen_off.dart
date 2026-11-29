import 'package:flutter_riverpod/flutter_riverpod.dart';

// Cada vez que el dispositivo apaga la pantalla. De dónde sale se decide en la raíz de
// composición (lib/app/composition.dart). Sin decirlo, nunca: así es en la versión web,
// que no se entera, y en las pruebas, que ponen el suyo.
final screenOffProvider = Provider<Stream<void>>((ref) => const Stream.empty());
