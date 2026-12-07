import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/side_panel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/widgets/panel_text_field.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/center_editor.dart';
import '../../domain/model/center_data.dart';
import '../../domain/model/center_detail.dart';
import '../../domain/model/centers_failure.dart';
import 'centers_failure_text.dart';

/// Los datos que el panel lleva de un centro, para cambiarlos: cómo se llama, a quién se
/// llama y las notas. Sus fechas se cambian en su estado, y no se tocan aquí.
class EditCenterPanel extends ConsumerStatefulWidget {
  const EditCenterPanel({
    required this.center,
    required this.onClose,
    super.key,
  });

  final CenterDetail center;

  /// Se cierra: al guardar, o sin haber cambiado nada.
  final VoidCallback onClose;

  @override
  ConsumerState<EditCenterPanel> createState() => _EditCenterPanelState();
}

class _EditCenterPanelState extends ConsumerState<EditCenterPanel> {
  late final _tradeName = TextEditingController(text: widget.center.tradeName);
  late final _ownerName = TextEditingController(text: widget.center.ownerName);
  late final _ownerEmail = TextEditingController(
    text: widget.center.ownerEmail,
  );
  late final _ownerPhone = TextEditingController(
    text: widget.center.ownerPhone,
  );
  late final _notes = TextEditingController(text: widget.center.notes);
  bool _busy = false;
  CentersFailure? _failure;

  @override
  void dispose() {
    _tradeName.dispose();
    _ownerName.dispose();
    _ownerEmail.dispose();
    _ownerPhone.dispose();
    _notes.dispose();
    super.dispose();
  }

  CenterData get _draft => CenterData(
    tradeName: _tradeName.text,
    ownerName: _ownerName.text,
    ownerEmail: _ownerEmail.text,
    ownerPhone: _ownerPhone.text,
    trialEndsOn: widget.center.trialEndsOn,
    paidUntil: widget.center.paidUntil,
    notes: _notes.text,
  );

  /// Al escribir cambia si se puede guardar.
  void _typed(String _) => setState(() {});

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      await ref.read(centerEditorProvider).save(widget.center.id, _draft);
      if (mounted) {
        widget.onClose();
      }
    } on CentersFailure catch (failure) {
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
    final failure = _failure;

    return SidePanel(
      onDismiss: _busy ? null : widget.onClose,
      children: [
        Text(l10n.centerEditTitle, style: text.headlineMedium),
        const SizedBox(height: 18),
        PanelTextField(
          controller: _tradeName,
          label: l10n.centerTradeName,
          onChanged: _typed,
        ),
        const SizedBox(height: 6),
        Text(l10n.centerOwner, style: text.labelSmall),
        // Aire para el rótulo del primer campo, que sube al rellenarlo.
        const SizedBox(height: 14),
        PanelTextField(
          controller: _ownerName,
          label: l10n.centerOwnerName,
          onChanged: _typed,
        ),
        PanelTextField(
          controller: _ownerEmail,
          label: l10n.centerContactEmail,
          onChanged: _typed,
          keyboard: TextInputType.emailAddress,
          maxLength: 254,
        ),
        PanelTextField(
          controller: _ownerPhone,
          label: l10n.centerOwnerPhone,
          onChanged: _typed,
          keyboard: TextInputType.phone,
          maxLength: 30,
        ),
        Text(
          l10n.centerEditOwnerHint,
          style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
        ),
        const SizedBox(height: 18),
        PanelTextField(
          controller: _notes,
          label: l10n.centerNotes,
          onChanged: _typed,
          maxLength: 4000,
          lines: 4,
        ),
        if (failure != null) ...[
          NoticeBanner(
            text: centersFailureText(
              l10n,
              failure,
              fallback: l10n.centerSaveError,
            ),
          ),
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
              onPressed: _busy || !_draft.valid ? null : _save,
              child: Text(l10n.save),
            ),
          ],
        ),
      ],
    );
  }
}
