/// Un teléfono como se lee: un móvil de Perú en grupos de tres, «+51 987 654 321».
/// Cualquier otro se deja como está escrito.
String phoneText(String phone) {
  final peruMobile = RegExp(r'^\+51(\d{3})(\d{3})(\d{3})$').firstMatch(phone);
  if (peruMobile == null) {
    return phone;
  }
  return '+51 ${peruMobile[1]} ${peruMobile[2]} ${peruMobile[3]}';
}
