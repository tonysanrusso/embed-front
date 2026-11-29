import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/widgets/panel_card.dart';
import '../../../../core/ui/widgets/side_panel.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/center_editor.dart';
import '../../application/centers_ports.dart';
import '../../domain/model/center_administrator.dart';
import '../../domain/model/center_data.dart';
import '../../domain/model/center_detail.dart';
import '../../domain/model/centers_failure.dart';
import '../../domain/model/email.dart';
import 'centers_failure_text.dart';

/// Quién entra a administrar el centro: con qué correo y cuándo fue la última vez. A quien
/// todavía no ha entrado con su correo, superadmin le reenvía la invitación; a cualquiera le
/// puede cambiar el correo.
class CenterAccessCard extends ConsumerStatefulWidget {
  const CenterAccessCard({
    required this.center,
    required this.superadmin,
    super.key,
  });

  final CenterDetail center;
  final bool superadmin;

  @override
  ConsumerState<CenterAccessCard> createState() => _CenterAccessCardState();
}

class _CenterAccessCardState extends ConsumerState<CenterAccessCard> {
  final _email = TextEditingController();

  /// A quién se le está cambiando el correo, por su identificador.
  String? _changing;

  /// Cambiar también el correo de contacto del centro, cuando es el mismo.
  bool _alsoContact = true;
  bool _busy = false;
  String? _notice;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _failed(AppLocalizations l10n, CentersFailure failure, String fallback) {
    if (!mounted) {
      return;
    }
    final gone = failure.reason == CentersFailureReason.administratorGone;
    if (gone || failure.reason == CentersFailureReason.invitationAccepted) {
      // La lista que se ve ya no es la de verdad.
      ref.invalidate(centerAdministratorsProvider(widget.center.id));
    }
    setState(() {
      _busy = false;
      _error = centersFailureText(l10n, failure, fallback: fallback);
      if (gone) {
        _changing = null;
      }
    });
  }

  Future<void> _reissue(CenterAdministrator administrator) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _notice = null;
      _error = null;
    });
    try {
      await ref
          .read(centerEditorProvider)
          .reissueInvitation(widget.center.id, administrator.loginEmail);
      if (mounted) {
        setState(() {
          _busy = false;
          _notice = l10n.centerAccessReissued(administrator.loginEmail);
        });
      }
    } on CentersFailure catch (failure) {
      _failed(l10n, failure, l10n.centerAccessReissueError);
    }
  }

  Future<void> _change(CenterAdministrator administrator) async {
    final l10n = AppLocalizations.of(context);
    final center = widget.center;
    final editor = ref.read(centerEditorProvider);
    final email = _email.text.trim().toLowerCase();
    final alsoContact =
        _alsoContact && center.ownerEmail == administrator.loginEmail;
    setState(() {
      _busy = true;
      _notice = null;
      _error = null;
    });
    try {
      await editor.changeLoginEmail(center.id, administrator.employeeId, email);
    } on CentersFailure catch (failure) {
      _failed(l10n, failure, l10n.centerAccessChangeError);
      return;
    }
    // El acceso ya está cambiado: si lo del contacto no sale, se dice aparte.
    String? contactError;
    if (alsoContact) {
      try {
        await editor.save(center.id, CenterData.of(center).contactingAt(email));
      } on CentersFailure {
        contactError = l10n.centerAccessContactKept;
      }
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _changing = null;
        _notice = l10n.centerAccessChanged(email);
        _error = contactError;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final when = DateFormat.yMMMd(Localizations.localeOf(context).toString())
        .add_Hm();
    final center = widget.center;
    final administrators = ref.watch(centerAdministratorsProvider(center.id));
    final loaded = administrators.value;
    final notice = _notice;
    final error = _error;

    List<Widget> changeForm(CenterAdministrator administrator) {
      final email = _email.text.trim().toLowerCase();
      return [
        const SizedBox(height: 14),
        PanelTextField(
          controller: _email,
          label: l10n.centerAccessNewEmail,
          onChanged: (_) => setState(() {}),
          keyboard: TextInputType.emailAddress,
          maxLength: 254,
        ),
        // Solo cuando el de contacto es ese mismo: si no, no tiene nada que ver.
        if (center.ownerEmail == administrator.loginEmail)
          Row(
            children: [
              Checkbox(
                value: _alsoContact,
                onChanged: _busy
                    ? null
                    : (value) => setState(() => _alsoContact = value ?? false),
              ),
              Expanded(
                child: Text(
                  l10n.centerAccessAlsoContact,
                  style: text.bodyMedium?.copyWith(color: AppColors.ink),
                ),
              ),
            ],
          ),
        const SizedBox(height: 4),
        Text(l10n.centerAccessChangeHint, style: muted),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.end,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 10,
          runSpacing: 8,
          children: [
            TextButton(
              onPressed: _busy
                  ? null
                  : () => setState(() {
                      _changing = null;
                      _error = null;
                    }),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed:
                  _busy ||
                      !looksLikeEmail(email) ||
                      email == administrator.loginEmail
                  ? null
                  : () => _change(administrator),
              child: Text(l10n.centerAccessChangeSubmit),
            ),
          ],
        ),
      ];
    }

    // La etiqueta va a su ancho, no al de la tarjeta.
    Widget tag(String label, StatusTone tone) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: StatusTag(label, tone: tone),
      ),
    );

    Widget person(CenterAdministrator administrator) => DecoratedBox(
      key: ValueKey(administrator.employeeId),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.mist)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              administrator.fullName,
              style: text.titleMedium?.copyWith(
                color: administrator.active ? null : AppColors.inkMuted,
              ),
            ),
            Text(administrator.loginEmail, style: text.bodyMedium),
            if (!administrator.active) ...[
              tag(l10n.centerAccessDisabled, StatusTone.inactive),
              Text(l10n.centerAccessInactive, style: text.bodySmall),
            ] else
              switch (administrator.lastLoginAt) {
                // Que no haya entrado nunca es la pista de que la invitación no llegó.
                null => tag(l10n.centerAccessNever, StatusTone.attention),
                final last => Text(
                  l10n.centerAccessLast(when.format(last)),
                  style: text.bodySmall,
                ),
              },
            // Entra con su PIN, pero aún no con el correo que se le ha cambiado.
            if (administrator.active &&
                administrator.invitationPending &&
                administrator.lastLoginAt != null)
              tag(l10n.centerAccessPendingEmail, StatusTone.attention),
            if (_changing == administrator.employeeId)
              ...changeForm(administrator)
            else if (widget.superadmin && administrator.active) ...[
              const SizedBox(height: 4),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 4,
                children: [
                  if (administrator.invitationPending)
                    TextButton(
                      onPressed: _busy ? null : () => _reissue(administrator),
                      child: Text(l10n.centerAccessReissue),
                    ),
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () => setState(() {
                            _changing = administrator.employeeId;
                            _email.clear();
                            _alsoContact = true;
                            _notice = null;
                            _error = null;
                          }),
                    child: Text(l10n.centerAccessChange),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );

    return PanelCard(
      title: l10n.centerAccessTitle,
      children: [
        if (notice != null) ...[
          NoticeBanner(text: notice, blocking: false),
          const SizedBox(height: 10),
        ],
        if (error != null) ...[
          NoticeBanner(text: error),
          const SizedBox(height: 10),
        ],
        if (loaded != null) ...[
          for (final administrator in loaded) person(administrator),
          if (!widget.superadmin) ...[
            const SizedBox(height: 8),
            Text(l10n.centerAccessSuperadminOnly, style: muted),
          ],
        ] else if (administrators.hasError)
          Row(
            children: [
              Expanded(child: Text(l10n.centerAccessLoadError, style: muted)),
              TextButton(
                onPressed: () =>
                    ref.invalidate(centerAdministratorsProvider(center.id)),
                child: Text(l10n.retry),
              ),
            ],
          )
        else
          const Padding(
            padding: EdgeInsets.all(10),
            child: Center(child: CircularProgressIndicator()),
          ),
      ],
    );
  }
}
