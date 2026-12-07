import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';
import 'package:embed_shared/ui/widgets/side_panel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/widgets/panel_text_field.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/platform_ports.dart';
import '../../domain/model/panel_member.dart';
import '../../domain/model/panel_team_failure.dart';
import 'panel_team_failure_text.dart';

/// El alta de alguien del equipo, a un lado de la lista: quién es, con qué correo entra y
/// qué puede hacer. La contraseña la fija esa persona desde el correo que recibe.
class NewPanelMemberPanel extends ConsumerStatefulWidget {
  const NewPanelMemberPanel({
    required this.onClose,
    required this.onInvited,
    super.key,
  });

  final VoidCallback onClose;

  /// Ya tiene acceso: lleva si el correo ha salido.
  final ValueChanged<PanelInvitation> onInvited;

  @override
  ConsumerState<NewPanelMemberPanel> createState() =>
      _NewPanelMemberPanelState();
}

class _NewPanelMemberPanelState extends ConsumerState<NewPanelMemberPanel> {
  final _fullName = TextEditingController();
  final _email = TextEditingController();

  // Lo corriente es sumar a alguien de soporte: poder todo se elige a propósito.
  bool _superadmin = false;
  bool _busy = false;
  PanelTeamFailure? _failure;

  @override
  void dispose() {
    _fullName.dispose();
    _email.dispose();
    super.dispose();
  }

  NewPanelMember get _draft => NewPanelMember(
    fullName: _fullName.text,
    email: _email.text,
    superadmin: _superadmin,
  );

  /// Al escribir cambia si se puede invitar, y lo que falló deja de valer.
  void _typed(String _) => setState(() => _failure = null);

  Future<void> _invite() async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      final invitation = await ref.read(panelTeamEditorProvider).invite(_draft);
      if (mounted) {
        widget.onInvited(invitation);
      }
    } on PanelTeamFailure catch (failure) {
      if (mounted) {
        setState(() {
          _busy = false;
          _failure = failure;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final failure = _failure;
    return SidePanel(
      onDismiss: _busy ? null : widget.onClose,
      children: [
        Text(l10n.panelTeamNew, style: text.headlineMedium),
        const SizedBox(height: 6),
        Text(l10n.panelTeamNewAbout, style: muted),
        const SizedBox(height: 18),
        PanelTextField(
          controller: _fullName,
          label: l10n.panelTeamName,
          onChanged: _typed,
        ),
        PanelTextField(
          controller: _email,
          label: l10n.panelTeamEmail,
          onChanged: _typed,
          keyboard: TextInputType.emailAddress,
          maxLength: 254,
        ),
        Text(l10n.panelTeamRole, style: text.labelSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final superadmin in const [false, true])
              OptionButton(
                pill: true,
                label: superadmin ? l10n.roleSuperadmin : l10n.roleSupport,
                selected: _superadmin == superadmin,
                onTap: _busy
                    ? null
                    : () => setState(() => _superadmin = superadmin),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          _superadmin
              ? l10n.panelTeamRoleSuperadminHint
              : l10n.panelTeamRoleSupportHint,
          style: muted,
        ),
        const SizedBox(height: 18),
        if (failure != null) ...[
          NoticeBanner(text: panelTeamFailureText(l10n, failure)),
          const SizedBox(height: 12),
        ],
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(
              onPressed: _busy ? null : widget.onClose,
              child: Text(l10n.cancel),
            ),
            const SizedBox(width: 10),
            FilledButton(
              onPressed: _busy || !_draft.valid ? null : _invite,
              child: Text(l10n.panelTeamInvite),
            ),
          ],
        ),
      ],
    );
  }
}
