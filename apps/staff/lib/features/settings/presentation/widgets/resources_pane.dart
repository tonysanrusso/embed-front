import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/resources_editor.dart';
import '../../application/settings_ports.dart';
import '../../domain/model/center_resources.dart';
import 'named_list_form.dart';
import 'resource_blocks_form.dart';
import 'settings_card.dart';

/// El apartado «Espacios y máquinas»: dónde se atiende y qué se comparte. Dos listas que
/// se cambian en el sitio.
class ResourcesPane extends ConsumerWidget {
  const ResourcesPane({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final loaded = ref.watch(centerResourcesProvider);
    final editor = ref.read(resourcesEditorProvider);

    Widget card(ResourceKind kind, String title, String hint, String fresh) =>
        SettingsCard(
          title: title,
          value: loaded,
          onRetry: () => ref.invalidate(centerResourcesProvider),
          builder: (resources) => NamedListForm(
            key: ValueKey(kind),
            hint: hint,
            newLabel: fresh,
            maxLength: 80,
            entries: [
              for (final resource in resources.of(kind))
                NamedEntry(id: resource.id, name: resource.name),
            ],
            onAdd: (name) => editor.add(kind, name),
            onRename: (id, name) => editor.rename(kind, id, name),
            onMove: (id, step) => editor.move(kind, id, step),
            onRemove: (id) => editor.remove(kind, id),
          ),
        );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(40, 32, 40, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.settingsResources,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 18),
          card(
            ResourceKind.room,
            l10n.resourcesRoomsCard,
            l10n.resourcesRoomsHint,
            l10n.resourcesRoomNew,
          ),
          const SizedBox(height: 14),
          card(
            ResourceKind.equipment,
            l10n.resourcesEquipmentCard,
            l10n.resourcesEquipmentHint,
            l10n.resourcesEquipmentNew,
          ),
          const SizedBox(height: 14),
          SettingsCard(
            title: l10n.resourceBlocksCard,
            value: ref.watch(resourceBlocksProvider),
            onRetry: () => ref.invalidate(resourceBlocksProvider),
            builder: (blocks) => ResourceBlocksForm(
              // Los nombres salen de las listas de arriba; mientras cargan, sin ellos.
              resources: loaded.hasValue
                  ? loaded.requireValue
                  : const CenterResources(rooms: [], equipment: []),
              blocks: blocks,
            ),
          ),
        ],
      ),
    );
  }
}
