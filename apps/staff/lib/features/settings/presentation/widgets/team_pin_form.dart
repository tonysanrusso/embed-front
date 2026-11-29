import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/team_editor.dart';
import '../../domain/model/settings_failure.dart';
import '../../domain/model/team_member.dart';
import 'settings_failure_text.dart';

/// El PIN de alguien: ponérselo si no tiene, o uno nuevo si lo ha olvidado. Se guarda al
/// momento, aparte de la ficha.
class TeamPinForm extends ConsumerStatefulWidget {
  const TeamPinForm({required this.member, required this.onSaved, super.key});

  final TeamMember member;
  final VoidCallback onSaved;

  @override
  ConsumerState<TeamPinForm> createState() => _TeamPinFormState();
}

class _TeamPinFormState extends ConsumerState<TeamPinForm> {
  final _pin = TextEditingController();
  bool _busy = false;
  bool _justSaved = false;
  SettingsFailure? _failure;

  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      await ref.read(teamEditorProvider).setPin(widget.member.id, _pin.text);
      _pin.clear();
      _justSaved = true;
      widget.onSaved();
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
    final failure = _failure;
    final valid = _pin.text.length >= 4;
    final hasPin = _justSaved || widget.member.pinSet;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // En qué está su PIN; debajo, lo que supone o lo que se acaba de hacer.
                    if (hasPin)
                      StatusTag(l10n.teamPinHas, tone: StatusTone.positive)
                    else
                      StatusTag(l10n.teamNoPin, tone: StatusTone.attention),
                    const SizedBox(height: 6),
                    Text(
                      _justSaved
                          ? l10n.teamPinSaved
                          : hasPin
                          ? l10n.teamPinSet
                          : l10n.teamPinMissing,
                      style: text.bodyMedium?.copyWith(
                        color: AppColors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 16),
            SizedBox(
              width: 200,
              child: TextField(
                controller: _pin,
                onChanged: (_) => setState(() {
                  _failure = null;
                  _justSaved = false;
                }),
                maxLength: 6,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: l10n.teamPinNew,
                  helperText: l10n.teamPinHint,
                  counterText: '',
                ),
              ),
            ),
            const SizedBox(width: 12),
            OutlinedButton(
              onPressed: _busy || !valid ? null : _save,
              child: Text(l10n.teamPinSave),
            ),
          ],
        ),
        if (failure != null) ...[
          const SizedBox(height: 14),
          NoticeBanner(text: settingsFailureText(l10n, failure)),
        ],
      ],
    );
  }
}
