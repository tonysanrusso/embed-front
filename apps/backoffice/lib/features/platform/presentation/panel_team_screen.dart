import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/widgets/leading_tag.dart';
import '../../../core/ui/widgets/panel_card.dart';
import '../../../l10n/app_localizations.dart';
import '../application/platform_ports.dart';
import '../domain/model/panel_member.dart';
import '../domain/model/panel_team_failure.dart';
import 'widgets/new_panel_member_panel.dart';
import 'widgets/panel_team_failure_text.dart';

/// Quién entra a este panel. Solo la ve un superadmin: da acceso a alguien del equipo, le
/// reenvía la invitación mientras no haya entrado y le quita o le devuelve el acceso. A sí
/// mismo no se lo quita: se quedaría el panel sin nadie que lo lleve.
class PanelTeamScreen extends ConsumerStatefulWidget {
  const PanelTeamScreen({required this.currentUserId, super.key});

  /// Quien tiene la sesión, para no ofrecerle quitarse el acceso.
  final String currentUserId;

  @override
  ConsumerState<PanelTeamScreen> createState() => _PanelTeamScreenState();
}

class _PanelTeamScreenState extends ConsumerState<PanelTeamScreen> {
  bool _adding = false;

  /// A quién se le va a quitar el acceso: falta decir que sí.
  String? _removing;
  bool _busy = false;
  String? _notice;
  String? _error;

  /// Hace algo con una persona y dice cómo ha ido.
  Future<void> _run(Future<String?> Function() action) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _notice = null;
      _error = null;
    });
    String? notice;
    String? error;
    try {
      notice = await action();
    } on PanelTeamFailure catch (failure) {
      error = panelTeamFailureText(l10n, failure);
      if (failure.reason == PanelTeamFailureReason.gone ||
          failure.reason == PanelTeamFailureReason.notPending) {
        // La lista que se ve ya no es la de verdad.
        ref.invalidate(panelTeamProvider);
      }
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _removing = null;
        _notice = notice;
        _error = error;
      });
    }
  }

  String _invitedText(AppLocalizations l10n, PanelInvitation invitation) =>
      invitation.sent
      ? l10n.panelTeamInvited(invitation.member.email)
      : l10n.panelTeamInvitedNotSent(invitation.member.email);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final when = DateFormat.yMMMd(Localizations.localeOf(context).toString())
        .add_Hm();
    final editor = ref.read(panelTeamEditorProvider);
    final team = ref.watch(panelTeamProvider);
    final loaded = team.value;
    final notice = _notice;
    final error = _error;

    Widget person(PanelMember member) {
      final self = member.id == widget.currentUserId;
      return DecoratedBox(
        key: ValueKey(member.id),
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.mist)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          member.fullName,
                          style: text.titleMedium?.copyWith(
                            color: member.active ? null : AppColors.inkMuted,
                          ),
                        ),
                        Text(member.email, style: text.bodyMedium),
                      ],
                    ),
                  ),
                  Text(
                    member.superadmin ? l10n.roleSuperadmin : l10n.roleSupport,
                    style: text.bodyMedium?.copyWith(color: AppColors.inkSoft),
                  ),
                ],
              ),
              if (!member.active)
                LeadingTag(l10n.panelTeamNoAccess, tone: StatusTone.inactive)
              else
                switch (member.lastLoginAt) {
                  // Que no haya entrado nunca es la pista de que la invitación no llegó.
                  null => LeadingTag(
                    l10n.panelTeamNever,
                    tone: StatusTone.attention,
                  ),
                  final last => Text(
                    l10n.panelTeamLast(when.format(last)),
                    style: text.bodySmall,
                  ),
                },
              if (_removing == member.id) ...[
                const SizedBox(height: 10),
                NoticeBanner(
                  text: l10n.panelTeamRemoveConfirm(member.fullName),
                  blocking: false,
                ),
                const SizedBox(height: 10),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 10,
                  children: [
                    TextButton(
                      onPressed: _busy
                          ? null
                          : () => setState(() => _removing = null),
                      child: Text(l10n.cancel),
                    ),
                    FilledButton(
                      onPressed: _busy
                          ? null
                          : () => _run(() async {
                              await editor.setActive(member.id, active: false);
                              return l10n.panelTeamRemoved(member.fullName);
                            }),
                      child: Text(l10n.panelTeamRemoveYes),
                    ),
                  ],
                ),
              ] else if (self)
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Text(l10n.panelTeamYou, style: text.bodySmall),
                )
              else
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    if (member.invitationPending)
                      TextButton(
                        onPressed: _busy
                            ? null
                            : () => _run(
                                () async => _invitedText(
                                  l10n,
                                  await editor.reissueInvitation(member.id),
                                ),
                              ),
                        child: Text(l10n.panelTeamReissue),
                      ),
                    if (member.active)
                      TextButton(
                        onPressed: _busy
                            ? null
                            : () => setState(() {
                                _removing = member.id;
                                _notice = null;
                                _error = null;
                              }),
                        child: Text(l10n.panelTeamRemove),
                      )
                    else
                      TextButton(
                        onPressed: _busy
                            ? null
                            : () => _run(() async {
                                await editor.setActive(member.id, active: true);
                                return l10n.panelTeamRestored(member.fullName);
                              }),
                        child: Text(l10n.panelTeamRestore),
                      ),
                  ],
                ),
            ],
          ),
        ),
      );
    }

    return Stack(
      // Ocupa todo su hueco aunque el equipo sea corto: el alta se abre sobre él, a un lado.
      fit: StackFit.expand,
      children: [
        ListView(
          padding: const EdgeInsets.fromLTRB(40, 32, 40, 32),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.sectionPanelTeam,
                    style: text.headlineMedium,
                  ),
                ),
                FilledButton(
                  onPressed: () => setState(() {
                    _adding = true;
                    _notice = null;
                    _error = null;
                  }),
                  child: Text(l10n.panelTeamAdd),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              l10n.panelTeamAbout,
              style: text.bodyLarge?.copyWith(color: AppColors.inkSoft),
            ),
            const SizedBox(height: 24),
            if (notice != null) ...[
              NoticeBanner(text: notice, blocking: false),
              const SizedBox(height: 14),
            ],
            if (error != null) ...[
              NoticeBanner(text: error),
              const SizedBox(height: 14),
            ],
            // Con un fallo manda el fallo: un equipo de antes de guardar no es el que hay.
            if (loaded == null || team.hasError)
              team.hasError
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.panelTeamLoadError, style: text.bodyLarge),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: () => ref.invalidate(panelTeamProvider),
                          child: Text(l10n.retry),
                        ),
                      ],
                    )
                  : const Align(
                      alignment: Alignment.centerLeft,
                      child: CircularProgressIndicator(),
                    )
            else
              PanelCard(
                title: l10n.panelTeamCard,
                children: [for (final member in loaded) person(member)],
              ),
          ],
        ),
        if (_adding)
          Positioned.fill(
            child: NewPanelMemberPanel(
              onClose: () => setState(() => _adding = false),
              onInvited: (invitation) => setState(() {
                _adding = false;
                _notice = _invitedText(l10n, invitation);
              }),
            ),
          ),
      ],
    );
  }
}
