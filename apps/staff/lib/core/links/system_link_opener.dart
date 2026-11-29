import 'package:flutter/services.dart';

/// Abre un enlace con Android, a través del canal que atiende `MainActivity`.
const _channel = MethodChannel('embed/links');

Future<bool> openLinkWithSystem(Uri link) async {
  try {
    final opened = await _channel.invokeMethod<bool>('open', {
      'url': link.toString(),
    });
    return opened ?? false;
  } on PlatformException {
    return false;
  } on MissingPluginException {
    // Una plataforma sin ese canal: no hay con qué abrirlo.
    return false;
  }
}
