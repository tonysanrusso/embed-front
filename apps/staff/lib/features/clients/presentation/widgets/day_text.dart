import 'package:flutter/services.dart';

import '../../../../l10n/app_localizations.dart';

/// Una fecha como se escribe en un formulario: `14/05/1994`.
String dayText(DateTime day) =>
    '${day.day.toString().padLeft(2, '0')}/'
    '${day.month.toString().padLeft(2, '0')}/${day.year}';

/// Por qué lo escrito no vale como fecha.
enum DayProblem {
  /// No está escrita como día, mes y año.
  malformed,

  /// Está bien escrita, pero ese día no existe: 31/02.
  notReal,

  /// Existe, pero aún no ha llegado.
  future,
}

/// La fecha escrita como día, mes y año entre barras —como la deja [DayInputFormatter]—;
/// `null` si no es una fecha que haya existido ya.
DateTime? parseDay(String text) => _read(text).date;

/// Qué le pasa a lo escrito, si no vale como fecha; `null` si vale.
DayProblem? dayProblem(String text) => _read(text).problem;

/// Lo que se le dice a quien la ha escrito.
String dayProblemText(AppLocalizations l10n, DayProblem problem) =>
    switch (problem) {
      DayProblem.malformed => l10n.clientFormBirthInvalid,
      DayProblem.notReal => l10n.dayNotReal,
      DayProblem.future => l10n.dayFuture,
    };

({DateTime? date, DayProblem? problem}) _read(String text) {
  const malformed = (date: null, problem: DayProblem.malformed);
  final parts = text.trim().split('/');
  if (parts.length != 3) {
    return malformed;
  }
  final [day, month, year] = parts.map(int.tryParse).toList();
  if (day == null || month == null || year == null || year < 1900) {
    return malformed;
  }
  final date = DateTime(year, month, day);
  // 31/02 no es una fecha: el calendario la llevaría a marzo.
  if (date.day != day || date.month != month) {
    return (date: null, problem: DayProblem.notReal);
  }
  return date.isAfter(DateTime.now())
      ? (date: null, problem: DayProblem.future)
      : (date: date, problem: null);
}

/// Pone las barras de una fecha mientras se escribe.
///
/// Con el teclado de números de la tablet lo natural es teclear `14051994` de corrido: queda
/// `14/05/1994`. Quien prefiera separar a mano —`1/5/1994`, con barra, guion, punto o
/// espacio— puede: su separador se respeta y pasa a ser una barra. Lo que no es parte de
/// una fecha no entra.
class DayInputFormatter extends TextInputFormatter {
  const DayInputFormatter();

  /// Las cifras que caben en el día, en el mes y en el año.
  static const _sizes = [2, 2, 4];
  static final _digit = RegExp(r'\d');
  static final _separator = RegExp(r'[/.\-\s]');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final typed = newValue.text;
    final out = StringBuffer();
    var part = 0;
    var digits = 0;
    // Dónde queda el cursor: delante de lo mismo que tenía delante.
    int? caret;
    for (var i = 0; i < typed.length; i++) {
      if (i == newValue.selection.baseOffset) {
        caret = out.length;
      }
      final char = typed[i];
      final last = part == _sizes.length - 1;
      if (_digit.hasMatch(char)) {
        if (digits == _sizes[part]) {
          if (last) {
            continue;
          }
          out.write('/');
          part++;
          digits = 0;
        }
        out.write(char);
        digits++;
      } else if (_separator.hasMatch(char) && digits > 0 && !last) {
        out.write('/');
        part++;
        digits = 0;
      }
    }
    return TextEditingValue(
      text: out.toString(),
      selection: TextSelection.collapsed(offset: caret ?? out.length),
    );
  }
}
