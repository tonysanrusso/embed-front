import 'package:material_ui/material_ui.dart';

/// Elige un día con el calendario de Material, hasta dos años por delante.
Future<DateTime?> pickDateWithMaterial(
  BuildContext context, {
  required String title,
  required DateTime initial,
  required DateTime first,
}) => showDatePicker(
  context: context,
  helpText: title,
  initialDate: initial.isBefore(first) ? first : initial,
  firstDate: first,
  lastDate: DateTime(first.year + 2, first.month, first.day),
);
