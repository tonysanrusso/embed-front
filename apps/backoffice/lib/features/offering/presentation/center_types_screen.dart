import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../application/center_types_controller.dart';
import '../domain/model/center_type.dart';
import '../domain/model/offering_failure.dart';
import 'widgets/center_type_panel.dart';
import 'widgets/offered_list_screen.dart';
import 'widgets/offering_failure_text.dart';

/// Los tipos de centro: lo que un centro puede decir que es. De su tipo salen los módulos
/// que se le proponen y su catálogo base.
class CenterTypesScreen extends ConsumerStatefulWidget {
  const CenterTypesScreen({super.key});

  @override
  ConsumerState<CenterTypesScreen> createState() => _CenterTypesScreenState();
}

class _CenterTypesScreenState extends ConsumerState<CenterTypesScreen> {
  /// El tipo que se está cambiando, por su código.
  String? _editing;
  bool _creating = false;
  bool _moving = false;
  String? _error;

  Future<void> _move(String code, {required bool up}) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _moving = true;
      _error = null;
    });
    String? error;
    try {
      await ref.read(centerTypesControllerProvider.notifier).move(code, up: up);
    } on OfferingFailure catch (failure) {
      error = offeringFailureText(
        l10n,
        failure,
        nameTaken: l10n.centerTypeNameTaken,
        fallback: l10n.offeredMoveError,
      );
    }
    if (mounted) {
      setState(() {
        _moving = false;
        _error = error;
      });
    }
  }

  void _close() => setState(() {
    _editing = null;
    _creating = false;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final types = ref.watch(centerTypesControllerProvider);
    final loaded = types.value;
    final editing = loaded?.where((type) => type.code == _editing).firstOrNull;

    String proposes(CenterTypeData data) {
      final record = data.modules.contains(OfferedModule.clinicalRecord);
      final photos = data.modules.contains(OfferedModule.clinicalPhotos);
      return record && photos
          ? l10n.centerTypeProposesBoth
          : record
          ? l10n.centerTypeProposesRecord
          : photos
          ? l10n.centerTypeProposesPhotos
          : l10n.centerTypeProposesNone;
    }

    return OfferedListScreen(
      title: l10n.sectionCenterTypes,
      about: l10n.centerTypesAbout,
      newLabel: l10n.centerTypeNew,
      emptyText: l10n.centerTypesNone,
      rows: loaded == null
          ? null
          : [
              for (final type in loaded)
                OfferedRow(
                  code: type.code,
                  title: type.data.name,
                  about: proposes(type.data),
                  active: type.active,
                ),
            ],
      failed: types.hasError,
      busy: _moving,
      error: _error,
      onRetry: () => ref.invalidate(centerTypesControllerProvider),
      onNew: () => setState(() {
        _creating = true;
        _error = null;
      }),
      onOpen: (code) => setState(() {
        _editing = code;
        _error = null;
      }),
      onMove: _move,
      panel: _creating
          ? CenterTypePanel(onClose: _close)
          : editing != null
          ? CenterTypePanel(
              key: ValueKey(editing.code),
              type: editing,
              onClose: _close,
            )
          : null,
    );
  }
}
