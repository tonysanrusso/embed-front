import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/side_panel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/widgets/panel_text_field.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/center_types_controller.dart';
import '../../domain/model/center_type.dart';
import '../../domain/model/offering_failure.dart';
import 'offered_list_screen.dart';
import 'offering_failure_text.dart';

/// Un tipo de centro, para darlo de alta o cambiarlo: su nombre, los módulos que propone y
/// si se ofrece.
class CenterTypePanel extends ConsumerStatefulWidget {
  const CenterTypePanel({required this.onClose, this.type, super.key});

  /// El que se cambia; `null` para dar de alta uno.
  final CenterType? type;

  /// Se cierra: al guardar, o sin haber cambiado nada.
  final VoidCallback onClose;

  @override
  ConsumerState<CenterTypePanel> createState() => _CenterTypePanelState();
}

class _CenterTypePanelState extends ConsumerState<CenterTypePanel> {
  late final _name = TextEditingController(text: widget.type?.data.name);
  late final Set<OfferedModule> _modules = {...?widget.type?.data.modules};
  late bool _active = widget.type?.active ?? true;
  bool _busy = false;
  OfferingFailure? _failure;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  CenterTypeData get _draft =>
      CenterTypeData(name: _name.text, modules: {..._modules}, active: _active);

  Future<void> _save() async {
    final controller = ref.read(centerTypesControllerProvider.notifier);
    final type = widget.type;
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      if (type == null) {
        await controller.create(_draft);
      } else {
        await controller.change(type.code, _draft);
      }
      if (mounted) {
        widget.onClose();
      }
    } on OfferingFailure catch (failure) {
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

    Widget module(OfferedModule module, String name) => InkWell(
      onTap: _busy
          ? null
          : () => setState(
              () => _modules.contains(module)
                  ? _modules.remove(module)
                  : _modules.add(module),
            ),
      child: Row(
        children: [
          Checkbox(
            key: ValueKey(module),
            value: _modules.contains(module),
            onChanged: _busy
                ? null
                : (on) => setState(
                    () => on ?? false
                        ? _modules.add(module)
                        : _modules.remove(module),
                  ),
          ),
          Expanded(
            child: Text(
              name,
              style: text.bodyLarge?.copyWith(color: AppColors.ink),
            ),
          ),
        ],
      ),
    );

    return SidePanel(
      onDismiss: _busy ? null : widget.onClose,
      children: [
        Text(
          widget.type?.data.name ?? l10n.centerTypeNew,
          style: text.headlineMedium,
        ),
        const SizedBox(height: 18),
        PanelTextField(
          controller: _name,
          label: l10n.centerTypeName,
          onChanged: (_) => setState(() {}),
          maxLength: 100,
        ),
        const SizedBox(height: 6),
        Text(l10n.centerTypeProposes, style: text.labelSmall),
        const SizedBox(height: 4),
        module(OfferedModule.clinicalRecord, l10n.moduleClinicalRecord),
        module(OfferedModule.clinicalPhotos, l10n.moduleClinicalPhotos),
        // No se impide: el centro puede recibir la ficha de otro de sus tipos.
        if (_modules.contains(OfferedModule.clinicalPhotos) &&
            !_modules.contains(OfferedModule.clinicalRecord)) ...[
          const SizedBox(height: 4),
          Text(
            l10n.centerTypePhotosNeedRecord,
            style: text.bodyMedium?.copyWith(color: AppColors.warning),
          ),
        ],
        const SizedBox(height: 4),
        Text(l10n.centerTypeProposesHint, style: muted),
        const SizedBox(height: 18),
        OfferedSwitch(
          value: _active,
          onChanged: _busy ? null : (on) => setState(() => _active = on),
        ),
        const SizedBox(height: 18),
        if (failure != null) ...[
          NoticeBanner(
            text: offeringFailureText(
              l10n,
              failure,
              nameTaken: l10n.centerTypeNameTaken,
              fallback: l10n.offeredSaveError,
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
