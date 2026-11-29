/// Dónde está el centro y cómo se le llama o se le escribe. La dirección sale en los
/// recordatorios de cita; el teléfono y el WhatsApp, en los mensajes que los pidan.
class BranchContact {
  const BranchContact({
    required this.address,
    required this.phone,
    required this.whatsapp,
  });

  /// Quita lo que no cuenta: espacios de más, y `null` si no queda nada.
  factory BranchContact.typed({
    required String address,
    required String phone,
    required String whatsapp,
  }) {
    String? orNull(String text) => text.trim().isEmpty ? null : text.trim();
    final number = whatsapp.replaceAll(RegExp(r'[\s\-().]'), '');
    return BranchContact(
      address: orNull(address),
      phone: orNull(phone),
      whatsapp: number.isEmpty ? null : number,
    );
  }

  /// El formato de un número de WhatsApp: el prefijo del país y el número, sin espacios.
  static final _international = RegExp(r'^\+[1-9][0-9]{6,14}$');

  final String? address;

  /// Tal como el centro lo escribe: «(01) 444 5566».
  final String? phone;

  /// Con el prefijo del país y sin espacios: «+51987654321».
  final String? whatsapp;

  /// El WhatsApp, si se ha puesto, lleva su prefijo del país.
  bool get whatsappValid =>
      whatsapp == null || _international.hasMatch(whatsapp!);

  @override
  bool operator ==(Object other) =>
      other is BranchContact &&
      other.address == address &&
      other.phone == phone &&
      other.whatsapp == whatsapp;

  @override
  int get hashCode => Object.hash(address, phone, whatsapp);
}
