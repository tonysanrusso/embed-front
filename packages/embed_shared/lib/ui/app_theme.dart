import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Tipografías incluidas en este paquete (lib/fonts): Manrope para títulos y cifras, Inter
/// para texto y datos.
const _display = 'Manrope';
const _body = 'Inter';

ThemeData buildAppTheme() {
  const scheme = ColorScheme.light(
    primary: AppColors.accent,
    onPrimary: AppColors.white,
    surface: AppColors.white,
    onSurface: AppColors.ink,
    error: AppColors.danger,
    outline: AppColors.line,
  );
  const pill = StadiumBorder();
  const buttonText = TextStyle(
    fontFamily: _body,
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.stone,
    fontFamily: _body,
    textTheme: _textTheme,
    // El selector de horas pinta la hora con el estilo más grande del tema, que aquí es
    // el del reloj de la pantalla de PIN y no cabe en su casilla.
    timePickerTheme: const TimePickerThemeData(
      hourMinuteTextStyle: TextStyle(
        fontFamily: _display,
        fontSize: 48,
        fontWeight: FontWeight.w400,
        height: 1,
      ),
    ),
    // La raya que separa la cabecera del calendario, como las demás de la app.
    datePickerTheme: const DatePickerThemeData(dividerColor: AppColors.line),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 56),
        padding: const EdgeInsets.symmetric(horizontal: 28),
        shape: pill,
        textStyle: buttonText,
        disabledBackgroundColor: AppColors.mist,
        disabledForegroundColor: AppColors.inkSoft,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style:
          OutlinedButton.styleFrom(
            minimumSize: const Size(0, 56),
            padding: const EdgeInsets.symmetric(horizontal: 28),
            shape: pill,
            foregroundColor: AppColors.ink,
            textStyle: buttonText,
          ).copyWith(
            // Desactivado, el borde se apaga con el texto: si no, parece que se puede tocar.
            side: WidgetStateProperty.resolveWith(
              (states) => BorderSide(
                color: states.contains(WidgetState.disabled)
                    ? AppColors.line
                    : AppColors.ink,
                width: 1.5,
              ),
            ),
          ),
    ),
    // Una opción secundaria tiene forma de botón: sin ella se confunde con un texto más
    // de la pantalla. Suave, para no competir con la acción principal.
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 18),
        shape: pill,
        foregroundColor: AppColors.accent,
        backgroundColor: AppColors.accentTint,
        disabledForegroundColor: AppColors.inkMuted,
        disabledBackgroundColor: AppColors.neutralSoft,
        iconSize: 20,
        textStyle: buttonText.copyWith(fontSize: 15),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: _inputBorder(AppColors.line),
      enabledBorder: _inputBorder(AppColors.line),
      focusedBorder: _inputBorder(AppColors.accent, width: 1.5),
      errorBorder: _inputBorder(AppColors.danger),
      focusedErrorBorder: _inputBorder(AppColors.danger, width: 1.5),
      // Lo que se dice bajo un campo se lee entero: en uno estrecho, sin esto, el aviso
      // de lo que falta se corta en la primera línea.
      errorMaxLines: 3,
      helperMaxLines: 3,
    ),
  );
}

OutlineInputBorder _inputBorder(Color color, {double width = 1}) =>
    OutlineInputBorder(
      borderRadius: const BorderRadius.all(Radius.circular(12)),
      borderSide: BorderSide(color: color, width: width),
    );

const _textTheme = TextTheme(
  // Reloj de la pantalla de acceso.
  displayLarge: TextStyle(
    fontFamily: _display,
    fontSize: 104,
    fontWeight: FontWeight.w300,
    height: 1,
    letterSpacing: -3,
  ),
  // Título de pantalla.
  headlineLarge: TextStyle(
    fontFamily: _display,
    fontSize: 40,
    fontWeight: FontWeight.w300,
    height: 1.15,
    color: AppColors.ink,
  ),
  // Título de bloque.
  headlineMedium: TextStyle(
    fontFamily: _display,
    fontSize: 28,
    fontWeight: FontWeight.w400,
    height: 1.2,
    color: AppColors.ink,
  ),
  // Nombre en una lista o tarjeta.
  titleMedium: TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  ),
  bodyLarge: TextStyle(fontSize: 16, height: 1.5, color: AppColors.inkSoft),
  bodyMedium: TextStyle(fontSize: 15, height: 1.5, color: AppColors.inkSoft),
  bodySmall: TextStyle(fontSize: 13, height: 1.5, color: AppColors.inkMuted),
  // Etiqueta de sección, en mayúsculas.
  labelSmall: TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.7,
    color: AppColors.inkMuted,
  ),
);
