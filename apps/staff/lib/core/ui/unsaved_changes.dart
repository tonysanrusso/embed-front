import 'package:embed_shared/ui/app_colors.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// Una zona de la app con formularios que se guardan a mano: sabe si alguno tiene cambios
/// sin guardar, y pregunta antes de dejarlos atrás.
///
/// Cada formulario lo dice con un [UnsavedMark]; quien vaya a quitarlo de la pantalla
/// —cambiar de apartado, volver a la lista— pregunta antes con [confirmLeave].
class UnsavedChangesScope extends StatefulWidget {
  const UnsavedChangesScope({required this.child, super.key});

  final Widget child;

  /// Si se puede salir de donde se está: sí cuando no hay cambios sin guardar —o no hay
  /// zona que los lleve—, y si los hay, lo que conteste quien usa la app.
  static Future<bool> confirmLeave(BuildContext context) =>
      context
          .findAncestorStateOfType<UnsavedChangesScopeState>()
          ?.confirmLeave() ??
      Future.value(true);

  @override
  State<UnsavedChangesScope> createState() => UnsavedChangesScopeState();
}

class UnsavedChangesScopeState extends State<UnsavedChangesScope> {
  /// Los formularios que ahora mismo tienen cambios sin guardar.
  final _changed = <Object>{};

  Future<bool> confirmLeave() async {
    if (_changed.isEmpty) {
      return true;
    }
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        return AlertDialog(
          title: Text(l10n.unsavedTitle),
          content: Text(l10n.unsavedBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.unsavedStay),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.unsavedLeave),
            ),
          ],
        );
      },
    );
    return leave ?? false;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Dice a su [UnsavedChangesScope] si el formulario que envuelve tiene cambios sin guardar.
/// Fuera de una zona así no hace nada.
class UnsavedMark extends StatefulWidget {
  const UnsavedMark({required this.changed, required this.child, super.key});

  final bool changed;
  final Widget child;

  @override
  State<UnsavedMark> createState() => _UnsavedMarkState();
}

class _UnsavedMarkState extends State<UnsavedMark> {
  UnsavedChangesScopeState? _scope;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scope?._changed.remove(this);
    _scope = context.findAncestorStateOfType<UnsavedChangesScopeState>();
    _tell();
  }

  @override
  void didUpdateWidget(UnsavedMark oldWidget) {
    super.didUpdateWidget(oldWidget);
    _tell();
  }

  @override
  void dispose() {
    _scope?._changed.remove(this);
    super.dispose();
  }

  void _tell() {
    if (widget.changed) {
      _scope?._changed.add(this);
    } else {
      _scope?._changed.remove(this);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
