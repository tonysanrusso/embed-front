import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Abre un enlace con la app del dispositivo a la que le corresponda: un `https://wa.me/…`
/// abre WhatsApp con su conversación. Devuelve `false` si nada en el dispositivo lo abre.
typedef OpenLink = Future<bool> Function(Uri link);

// Con qué se abre se decide en la raíz de composición (lib/app/composition.dart), y los
// tests ponen su doble: el de verdad saca de la app.
final linkOpenerProvider = Provider<OpenLink>(
  (ref) => throw UnimplementedError('linkOpenerProvider sin implementación'),
);
