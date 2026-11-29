import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Pide una hora del día, partiendo de otra, y la devuelve en minutos desde la medianoche;
/// `null` si se cierra sin elegir.
typedef PickTime = Future<int?> Function(BuildContext context, int minuteOfDay);

// Con qué se elige una hora se decide en la raíz de composición (lib/app/composition.dart),
// y los tests ponen su doble: el selector de verdad es un diálogo del sistema.
final timePickerProvider = Provider<PickTime>(
  (ref) => throw UnimplementedError('timePickerProvider sin implementación'),
);
