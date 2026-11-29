import 'package:material_ui/material_ui.dart';

/// Elige una hora con el selector de Material, en el formato del idioma de la app.
Future<int?> pickTimeWithMaterial(BuildContext context, int minuteOfDay) async {
  final picked = await showTimePicker(
    context: context,
    initialTime: TimeOfDay(hour: minuteOfDay ~/ 60, minute: minuteOfDay % 60),
  );
  return picked == null ? null : picked.hour * 60 + picked.minute;
}
