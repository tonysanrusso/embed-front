import 'package:flutter/painting.dart';

/// Paleta de la app. El color solo se usa para indicar estado; todo lo demás es gris,
/// blanco y grafito, con un único acento.
abstract final class AppColors {
  static const white = Color(0xFFFFFFFF);

  /// Fondo general.
  static const stone = Color(0xFFF3F2EF);

  /// Líneas finas y bordes en reposo.
  static const mist = Color(0xFFE3E0DB);

  /// Bordes de campos y botones secundarios.
  static const line = Color(0xFFCFCAC3);

  /// Superficies oscuras: panel de marca y barra lateral.
  static const graphite = Color(0xFF222120);

  /// La sección elegida en la barra lateral.
  static const graphiteRaised = Color(0xFF3A3836);

  /// Texto principal.
  static const ink = Color(0xFF1B1A19);

  /// Texto secundario.
  static const inkSoft = Color(0xFF55514C);

  /// Etiquetas y ayudas.
  static const inkMuted = Color(0xFF6E6963);

  /// Texto secundario sobre grafito.
  static const onGraphiteMuted = Color(0xFFB8B2AA);

  /// Rótulos sobre grafito: más apagados que las opciones que encabezan.
  static const onGraphiteFaint = Color(0xFF8C867E);

  /// Acento: la acción principal de cada pantalla.
  static const accent = Color(0xFF6B4A36);

  /// Fondo suave del acento, para franjas y avisos que destacan sin pedir nada.
  static const accentSoft = Color(0xFFEDE9E6);

  /// Hecho y en orden: texto y su fondo.
  static const success = Color(0xFF25584D);
  static const successSoft = Color(0xFFE3EEEA);

  /// Fondo de las etiquetas de lo que está en espera, sin nada que hacer todavía.
  static const neutralSoft = Color(0xFFECEAE6);

  /// Algo asegurado o avisado (una cita confirmada): texto y su fondo.
  static const info = Color(0xFF2D5574);
  static const infoSoft = Color(0xFFE3EBF2);

  /// Fondo cálido del acento en las etiquetas: la clienta está aquí, o es lo tuyo.
  static const accentTint = Color(0xFFEFE5DD);

  /// Avisos que cortan el paso: texto y su fondo.
  static const danger = Color(0xFF8F2F23);
  static const dangerSoft = Color(0xFFF6E5E1);

  /// Avisos que no cortan el paso: texto y su fondo.
  static const warning = Color(0xFF7A4E0B);
  static const warningSoft = Color(0xFFF5ECDC);

  /// Velo sobre lo que queda debajo de un panel lateral.
  static const scrim = Color(0x33000000);

  /// Velo sobre la pantalla que queda debajo de otra que la tapa entera, y el más cerrado
  /// de cuando lo de encima no deja tocar nada más.
  static const veil = Color(0x66222120);
  static const veilStrong = Color(0x99222120);
}
