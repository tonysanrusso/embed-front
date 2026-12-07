import 'package:embed_shared/validation/email.dart';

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
    required this.chargingPermission,
    required this.active,
    this.email,
    this.phone,
    this.documentType,
    this.documentNumber,
    this.licenseNumber,
    this.levelId,
    this.color,
  });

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

  /// Una profesional que además cobra las citas en las que atiende, sin llevar la caja.
  final bool chargingPermission;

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

  /// Solo atiende: no lleva nada del centro. Reservar y cobrar ya van con la recepción y
  /// con la administración, así que esos dos permisos aparte son solo para ella.
  bool get onlyAttends => attends && roles.length == 1;

  bool get emailMissing => administers && email == null;

  bool get emailValid => email == null || looksLikeEmail(email!);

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
    chargingPermission: chargingPermission,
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
      other.chargingPermission == chargingPermission &&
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
    chargingPermission,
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

/// Lo que resulta de pasar a otra persona las citas por venir de alguien.
class HandoverResult {
  const HandoverResult({
    required this.toName,
    required this.moved,
    required this.left,
  });

  /// Quién las ha recibido.
  final String toName;

  /// Cuántas citas han pasado.
  final int moved;

  /// Las que no se han podido pasar, por hora: siguen con quien las tenía.
  final List<HandoverLeft> left;
}

/// Una cita que no se ha podido pasar.
class HandoverLeft {
  const HandoverLeft({
    required this.at,
    required this.message,
    this.clientName,
  });

  /// Cuándo es, en la hora de quien mira.
  final DateTime at;

  /// Vacío si es de una clienta de paso.
  final String? clientName;

  /// Por qué no se ha podido pasar, tal como lo dice el servidor.
  final String message;
}
