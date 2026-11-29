import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Pide un día, partiendo de otro y sin dejar elegir antes de [first]; `null` si se cierra
/// sin elegir. [title] dice qué día se está eligiendo: «Desde», «Hasta».
typedef PickDate = Future<DateTime?> Function(
  BuildContext context, {
  required String title,
  required DateTime initial,
  required DateTime first,
});

// Con qué se elige un día se decide en la raíz de composición (lib/app/composition.dart),
// y los tests ponen su doble: el selector de verdad es un diálogo del sistema.
final datePickerProvider = Provider<PickDate>(
  (ref) => throw UnimplementedError('datePickerProvider sin implementación'),
);
