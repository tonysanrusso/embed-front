const _plain = {
  'á': 'a',
  'à': 'a',
  'ä': 'a',
  'â': 'a',
  'ã': 'a',
  'é': 'e',
  'è': 'e',
  'ë': 'e',
  'ê': 'e',
  'í': 'i',
  'ì': 'i',
  'ï': 'i',
  'î': 'i',
  'ó': 'o',
  'ò': 'o',
  'ö': 'o',
  'ô': 'o',
  'õ': 'o',
  'ú': 'u',
  'ù': 'u',
  'ü': 'u',
  'û': 'u',
  'ñ': 'n',
  'ç': 'c',
};

/// Lo más largo que puede ser un código.
const _maxLength = 40;

/// El código con el que se guarda algo nuevo que la plataforma ofrece, sacado de su
/// nombre: «Peluquería y barbería» → `PELUQUERIA_Y_BARBERIA`. Empieza por letra, lleva
/// de 2 a 40 letras, cifras o guiones bajos, y no repite ninguno de los que ya hay
/// ([taken]): guardar con un código que existe cambiaría eso otro en vez de crear esto.
String referenceCodeFor(String name, Iterable<String> taken) {
  final letters = name
      .trim()
      .toLowerCase()
      .split('')
      .map((letter) => _plain[letter] ?? letter)
      .join()
      .toUpperCase();
  var base = letters
      .replaceAll(RegExp('[^A-Z0-9]+'), '_')
      .replaceAll(RegExp(r'^_+|_+$'), '');
  if (!base.startsWith(RegExp('[A-Z]'))) {
    base = 'X$base';
  }
  if (base.length < 2) {
    base = '${base}X';
  }
  final used = taken.toSet();
  String cut(String suffix) {
    final room = _maxLength - suffix.length;
    return '${base.length > room ? base.substring(0, room) : base}$suffix';
  }

  var code = cut('');
  for (var copy = 2; used.contains(code); copy++) {
    code = cut('_$copy');
  }
  return code;
}
