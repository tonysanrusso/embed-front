import 'package:embed_shared/validation/email.dart';

/// Alguien del equipo de la plataforma: quien entra a este panel.
class PanelMember {
  const PanelMember({
    required this.id,
    required this.fullName,
    required this.email,
    required this.superadmin,
    required this.active,
    this.lastLoginAt,
  });

  final String id;
  final String fullName;
  final String email;

  /// Puede todo. Si no, es de soporte.
  final bool superadmin;

  /// Tiene acceso al panel.
  final bool active;

  /// `null` si no ha entrado nunca.
  final DateTime? lastLoginAt;

  /// Tiene acceso y aún no ha entrado: la invitación se le puede volver a enviar.
  bool get invitationPending => active && lastLoginAt == null;
}

/// A quien se va a dar acceso al panel.
class NewPanelMember {
  const NewPanelMember({
    required this.fullName,
    required this.email,
    required this.superadmin,
  });

  final String fullName;
  final String email;
  final bool superadmin;

  /// Lo justo para no enviar al servidor algo que va a rechazar.
  bool get valid => fullName.trim().isNotEmpty && looksLikeEmail(email);
}

/// Lo que queda al invitar: la persona, y si el correo ha salido.
class PanelInvitation {
  const PanelInvitation({required this.member, required this.sent});

  final PanelMember member;

  /// Si no, la persona ya tiene acceso pero hay que volver a enviarle la invitación.
  final bool sent;
}
