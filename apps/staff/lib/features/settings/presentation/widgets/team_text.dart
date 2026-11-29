import 'dart:ui';

import '../../../../l10n/app_localizations.dart';
import '../../domain/model/team_member.dart';

/// Los colores entre los que se elige el de una profesional en la agenda.
const teamColors = [
  '#6B4A36',
  '#3E5C76',
  '#5A6152',
  '#7A3E3A',
  '#8A6D3B',
  '#5E4B6B',
  '#3F6B5E',
  '#8C5A5A',
];

/// El color de un `#RRGGBB`; `null` si no hay o no se entiende.
Color? teamColor(String? hex) {
  if (hex == null || hex.length != 7 || !hex.startsWith('#')) {
    return null;
  }
  final rgb = int.tryParse(hex.substring(1), radix: 16);
  return rgb == null ? null : Color(0xFF000000 | rgb);
}

String teamRoleLabel(AppLocalizations l10n, TeamRole role) => switch (role) {
  TeamRole.professional => l10n.teamRoleProfessional,
  TeamRole.reception => l10n.teamRoleReception,
  TeamRole.admin => l10n.teamRoleAdmin,
};

/// Lo que alguien hace en el centro, en una línea: «Atiende (Senior) · Recepción y caja».
String teamDoes(AppLocalizations l10n, TeamSheet sheet, TeamMemberData data) {
  final level = sheet.levelName(data.levelId);
  return [
    for (final role in TeamRole.values)
      if (data.roles.contains(role))
        role == TeamRole.professional && level != null
            ? '${teamRoleLabel(l10n, role)} ($level)'
            : teamRoleLabel(l10n, role),
  ].join(' · ');
}
