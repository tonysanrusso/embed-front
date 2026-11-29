import 'dart:async';

import 'package:flutter/services.dart';

/// El aviso de Android de que la pantalla se ha apagado, a través del canal que atiende
/// `MainActivity`. Solo la pantalla: elegir una foto o abrir otra app no avisa.
const _channel = MethodChannel('embed/screen');

/// Cada vez que Android apaga la pantalla. Se pide una vez, al componer la app.
Stream<void> screenOffFromSystem() {
  final events = StreamController<void>.broadcast();
  _channel.setMethodCallHandler((call) async {
    if (call.method == 'off') {
      events.add(null);
    }
  });
  return events.stream;
}
