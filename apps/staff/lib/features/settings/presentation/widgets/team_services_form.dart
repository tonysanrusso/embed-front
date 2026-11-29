import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/team_editor.dart';
import '../../domain/model/member_services.dart';
import '../../domain/model/settings_failure.dart';
import 'save_row.dart';
import 'settings_failure_text.dart';

/// Qué servicios hace alguien del equipo: los del catálogo, por categorías, para marcar
/// todos los suyos de una vez. Es lo mismo que marcarla en cada servicio.
class TeamServicesForm extends ConsumerStatefulWidget {
  const TeamServicesForm({
    required this.employeeId,
    required this.services,
    super.key,
  });

  final String employeeId;
  final MemberServices services;

  @override
  ConsumerState<TeamServicesForm> createState() => _TeamServicesFormState();
}

class _TeamServicesFormState extends ConsumerState<TeamServicesForm> {
  /// Lo que hay guardado: con ello se sabe si algo ha cambiado.
  late Set<String> _saved = widget.services.marked;
  late final _marked = {..._saved};
  bool _busy = false;
  bool _justSaved = false;
  SettingsFailure? _failure;

  bool get _changed =>
      _marked.length != _saved.length || !_marked.containsAll(_saved);

  void _toggle(String id) => setState(() {
    if (!_marked.remove(id)) {
      _marked.add(id);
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
      _saved = await ref.read(teamEditorProvider).setServices(
        widget.employeeId,
        {..._marked},
      );
      _justSaved = true;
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
    final groups = widget.services.groups;
    final failure = _failure;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);

    if (groups.isEmpty) {
      return Text(l10n.teamServicesNone, style: muted);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.teamServicesHint, style: muted),
        for (final group in groups) ...[
          const SizedBox(height: 14),
          Text(group.name, style: text.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final service in group.services)
                OptionButton(
                  label: service.name,
                  selected: _marked.contains(service.id),
                  pill: true,
                  onTap: () => _toggle(service.id),
                ),
            ],
          ),
        ],
        if (failure != null) ...[
          const SizedBox(height: 14),
          NoticeBanner(text: settingsFailureText(l10n, failure)),
        ],
        const SizedBox(height: 14),
        SaveRow(
          saved: _justSaved,
          changed: _changed,
          onSave: _busy || !_changed ? null : _save,
        ),
      ],
    );
  }
}
