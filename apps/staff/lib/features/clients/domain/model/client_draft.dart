/// Los datos de una clienta tal como se van a guardar, al darla de alta o al rectificarlos.
///
/// Se construye con lo escrito en pantalla: recorta espacios, deja el teléfono sin
/// separadores y da por no escrito lo que queda vacío.
class ClientDraft {
  ClientDraft({
    required String fullName,
    required String phone,
    String? email,
    String? documentType,
    String? documentNumber,
    this.birthDate,
    String? internalNotes,
    this.tagIds = const {},
  }) : fullName = fullName.trim(),
       phone = phone.replaceAll(_separators, ''),
       email = _filled(email),
       documentNumber = _filled(documentNumber),
       // El tipo no dice nada sin su número: van siempre juntos.
       documentType = _filled(documentNumber) == null
           ? null
           : _filled(documentType),
       internalNotes = _filled(internalNotes);

  /// Lo que se escribe entre las cifras de un teléfono para leerlo mejor.
  static final _separators = RegExp(r'[\s().-]');

  /// Un teléfono con el prefijo de su país, como lo usa WhatsApp: `+51987654321`.
  static final _phone = RegExp(r'^\+[1-9][0-9]{6,14}$');

  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final String fullName;
  final String phone;
  final String? email;
  final String? documentType;
  final String? documentNumber;
  final DateTime? birthDate;
  final String? internalNotes;

  /// Las etiquetas con las que queda.
  final Set<String> tagIds;

  bool get nameMissing => fullName.isEmpty;

  bool get phoneInvalid => !_phone.hasMatch(phone);

  bool get emailInvalid {
    final email = this.email;
    return email != null && !_email.hasMatch(email);
  }

  /// Se puede guardar. Si el documento vale para su tipo lo decide el servidor, que
  /// conoce el formato de cada uno.
  bool get valid => !nameMissing && !phoneInvalid && !emailInvalid;

  static String? _filled(String? text) {
    final trimmed = text?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }
}
