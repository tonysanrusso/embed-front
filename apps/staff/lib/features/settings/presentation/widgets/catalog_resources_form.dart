import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/catalog_editor.dart';
import '../../domain/model/catalog.dart';
import '../../domain/model/center_resources.dart';
import '../../domain/model/settings_failure.dart';
import 'save_row.dart';
import 'settings_failure_text.dart';

/// Dónde se hace un servicio y qué máquinas necesita. Los espacios son alternativas (vale
/// cualquiera que esté libre); las máquinas hacen falta todas a la vez.
class CatalogResourcesForm extends ConsumerStatefulWidget {
  const CatalogResourcesForm({
    required this.catalog,
    required this.sheet,
    required this.onChanged,
    super.key,
  });

  final Catalog catalog;
  final ServiceSheet sheet;

  /// Ha cambiado lo que ocupa el servicio.
  final VoidCallback onChanged;

  @override
  ConsumerState<CatalogResourcesForm> createState() =>
      _CatalogResourcesFormState();
}

class _CatalogResourcesFormState extends ConsumerState<CatalogResourcesForm> {
  /// Lo que hay guardado: con ello se sabe si algo ha cambiado.
  late Set<String> _savedRooms = widget.sheet.roomIds;
  late Set<String> _savedEquipment = widget.sheet.equipmentIds;
  late final _rooms = {..._savedRooms};
  late final _equipment = {..._savedEquipment};
  bool _busy = false;
  bool _justSaved = false;
  SettingsFailure? _failure;

  static bool _same(Set<String> a, Set<String> b) =>
      a.length == b.length && a.containsAll(b);

  void _toggle(Set<String> marked, String id) => setState(() {
    if (!marked.remove(id)) {
      marked.add(id);
    }
    _failure = null;
    _justSaved = false;
  });

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      final saved = await ref
          .read(catalogEditorProvider)
          .saveResources(
            widget.sheet.id,
            roomIds: {..._rooms},
            equipmentIds: {..._equipment},
          );
      _savedRooms = saved.roomIds;
      _savedEquipment = saved.equipmentIds;
      _justSaved = true;
      widget.onChanged();
    } on SettingsFailure catch (failure) {
      _failure = failure;
    }
    if (mounted) {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final resources = widget.catalog.resources;
    final failure = _failure;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);

    List<Widget> section(
      String title,
      String hint,
      String none,
      List<CenterResource> all,
      Set<String> marked,
    ) => [
      Text(title, style: text.titleMedium),
      const SizedBox(height: 2),
      Text(all.isEmpty ? none : hint, style: muted),
      if (all.isNotEmpty) ...[
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final resource in all)
              OptionButton(
                label: resource.name,
                selected: marked.contains(resource.id),
                pill: true,
                onTap: () => _toggle(marked, resource.id),
              ),
          ],
        ),
      ],
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...section(
          l10n.catalogRooms,
          l10n.catalogRoomsHint,
          l10n.catalogRoomsNone,
          resources.rooms,
          _rooms,
        ),
        const SizedBox(height: 16),
        ...section(
          l10n.catalogEquipment,
          l10n.catalogEquipmentHint,
          l10n.catalogEquipmentNone,
          resources.equipment,
          _equipment,
        ),
        if (failure != null) ...[
          const SizedBox(height: 14),
          NoticeBanner(text: settingsFailureText(l10n, failure)),
        ],
        const SizedBox(height: 14),
        SaveRow(
          saved: _justSaved,
          changed:
              !_same(_rooms, _savedRooms) ||
              !_same(_equipment, _savedEquipment),
          onSave:
              _busy ||
                  (_same(_rooms, _savedRooms) &&
                      _same(_equipment, _savedEquipment))
              ? null
              : _save,
        ),
      ],
    );
  }
}
