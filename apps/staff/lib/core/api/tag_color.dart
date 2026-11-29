/// El color de una etiqueta tal como lo da el back (`#RRGGBB`), como lo pinta la app:
/// opaco, `0xFFRRGGBB`. `null` si no lo trae o no vale.
int? tagColorOf(String? hex) {
  if (hex == null || hex.length != 7 || !hex.startsWith('#')) {
    return null;
  }
  final rgb = int.tryParse(hex.substring(1), radix: 16);
  return rgb == null ? null : 0xFF000000 | rgb;
}
