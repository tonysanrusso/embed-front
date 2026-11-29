/// Lo que alguien hace en el centro. Atender va aparte; de lo que lleva del centro, una
/// sola cosa: administrar ya incluye la recepción y la caja.
enum TeamRole { professional, reception, admin }

/// La ficha de una persona del equipo, tal como se rellena.
class TeamMemberData {
  const TeamMemberData({
    required this.fullName,
    required this.roles,
    required this.clinicalPermission,
    required this.schedulingPermission,
    required this.active,
    this.email,
    this.phone,
    this.documentType,
    this.documentNumber,
    this.licenseNumber,
    this.levelId,
    this.color,
  });

  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final String fullName;
  final Set<TeamRole> roles;

  /// Con él entra quien administra, y ahí le llega la invitación.
  final String? email;
  final String? phone;

  /// El código de un tipo de documento del país; va siempre junto al número.
  final String? documentType;
  final String? documentNumber;

  /// Número de colegiatura, si es profesional de salud colegiada.
  final String? licenseNumber;

  /// Su nivel como profesional, de los que tiene definidos el centro.
  final String? levelId;

  /// El color con el que sale en la agenda: `#RRGGBB`.
  final String? color;

  /// Ve la ficha clínica: alergias, cuestionarios, notas y fotos.
  final bool clinicalPermission;

  /// Una profesional que además puede reservar y mover citas.
  final bool schedulingPermission;

  /// `false`: ya no trabaja aquí. Su historial se queda.
  final bool active;

  bool get attends => roles.contains(TeamRole.professional);

  bool get administers => roles.contains(TeamRole.admin);

  /// Lo que lleva del centro: administra, recepción y caja, o nada (`null`).
  TeamRole? get desk => administers
      ? TeamRole.admin
      : roles.contains(TeamRole.reception)
      ? TeamRole.reception
      : null;

  /// Reservar y mover citas ya va con la recepción y con la administración: el permiso
  /// aparte solo tiene sentido para quien únicamente atiende.
  bool get schedulingIsOptional => attends && roles.length == 1;

  bool get emailMissing => administers && email == null;

  bool get emailValid => email == null || _email.hasMatch(email!);

  /// Hay número de documento, pero no se ha dicho qué documento es.
  bool get documentTypeMissing =>
      documentNumber != null && documentType == null;

  bool get valid =>
      fullName.isNotEmpty &&
      roles.isNotEmpty &&
      !emailMissing &&
      emailValid &&
      !documentTypeMissing;

  TeamMemberData withActive({required bool active}) => TeamMemberData(
    fullName: fullName,
    roles: roles,
    clinicalPermission: clinicalPermission,
    schedulingPermission: schedulingPermission,
    active: active,
    email: email,
    phone: phone,
    documentType: documentType,
    documentNumber: documentNumber,
    licenseNumber: licenseNumber,
    levelId: levelId,
    color: color,
  );

  @override
  bool operator ==(Object other) =>
      other is TeamMemberData &&
      other.fullName == fullName &&
      other.roles.length == roles.length &&
      other.roles.containsAll(roles) &&
      other.email == email &&
      other.phone == phone &&
      other.documentType == documentType &&
      other.documentNumber == documentNumber &&
      other.licenseNumber == licenseNumber &&
      other.levelId == levelId &&
      other.color == color &&
      other.clinicalPermission == clinicalPermission &&
      other.schedulingPermission == schedulingPermission &&
      other.active == active;

  @override
  int get hashCode => Object.hash(
    fullName,
    Object.hashAllUnordered(roles),
    email,
    phone,
    documentType,
    documentNumber,
    licenseNumber,
    levelId,
    color,
    clinicalPermission,
    schedulingPermission,
    active,
  );
}

/// Una persona del equipo.
class TeamMember {
  const TeamMember({
    required this.id,
    required this.data,
    required this.pinSet,
  });

  final String id;
  final TeamMemberData data;

  /// Si ya tiene PIN. Sin él no puede entrar en la tablet.
  final bool pinSet;
}

/// Un nivel de profesional de los que tiene definidos el centro.
class TeamLevel {
  const TeamLevel({required this.id, required this.name});

  final String id;
  final String name;
}

/// Un tipo de documento de identidad del país del centro.
class DocumentKind {
  const DocumentKind({
    required this.code,
    required this.name,
    required this.digitsOnly,
  });

  final String code;
  final String name;

  /// Su número son solo cifras: se escribe con el teclado numérico.
  final bool digitsOnly;
}

/// El equipo, con lo que hace falta para rellenar una ficha.
class TeamSheet {
  const TeamSheet({
    required this.members,
    required this.levels,
    required this.documentKinds,
  });

  /// Todas las personas, por nombre: las que trabajan aquí y las que ya no.
  final List<TeamMember> members;

  /// Los niveles en uso, del más básico al más alto.
  final List<TeamLevel> levels;
  final List<DocumentKind> documentKinds;

  List<TeamMember> get working => [
    for (final member in members)
      if (member.data.active) member,
  ];

  List<TeamMember> get former => [
    for (final member in members)
      if (!member.data.active) member,
  ];

  TeamMember? byId(String id) {
    for (final member in members) {
      if (member.id == id) {
        return member;
      }
    }
    return null;
  }

  /// Cuántas personas que trabajan aquí tienen ese nivel.
  int withLevel(String levelId) =>
      working.where((member) => member.data.levelId == levelId).length;

  String? levelName(String? id) {
    for (final level in levels) {
      if (level.id == id) {
        return level.name;
      }
    }
    return null;
  }
}
