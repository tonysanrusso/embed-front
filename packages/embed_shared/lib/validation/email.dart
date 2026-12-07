final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

/// Tiene pinta de correo: lo justo para no enviar al servidor algo que va a rechazar.
bool looksLikeEmail(String text) => _email.hasMatch(text.trim());
