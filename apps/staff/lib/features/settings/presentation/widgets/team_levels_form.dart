import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/team_editor.dart';
import '../../domain/model/team_member.dart';
import 'named_list_form.dart';

/// Los niveles de profesional del centro: añadir uno, cambiarle el nombre o quitarlo.
/// Cada cambio se guarda al momento.
class TeamLevelsForm extends ConsumerWidget {
  const TeamLevelsForm({required this.sheet, super.key});

  final TeamSheet sheet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final editor = ref.read(teamEditorProvider);
    return NamedListForm(
      hint: l10n.teamLevelsHint,
      newLabel: l10n.teamLevelNew,
      entries: [
        for (final level in sheet.levels)
          NamedEntry(
            id: level.id,
            name: level.name,
            note: l10n.teamLevelPeople(sheet.withLevel(level.id)),
          ),
      ],
      onAdd: editor.addLevel,
      onMove: editor.moveLevel,
      onRename: editor.renameLevel,
      onRemove: editor.removeLevel,
    );
  }
}
