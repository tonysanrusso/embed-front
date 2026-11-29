import 'package:embed_shared/ui/widgets/list_editor_parts.dart';

import '../../../../l10n/app_localizations.dart';

/// Los textos de las listas que se ordenan y se abren para cambiarlas, con las palabras de
/// la app.
ListEditorWords listEditorWords(AppLocalizations l10n) => ListEditorWords(
  moveUp: l10n.questionMoveUp,
  moveDown: l10n.questionMoveDown,
  change: l10n.questionChange,
  remove: l10n.scheduleDistinctRemove,
  done: l10n.questionDone,
  addOption: l10n.questionAddOption,
  option: l10n.questionOption,
);
