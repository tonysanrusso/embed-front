import 'package:embed_shared/ui/widgets/nudge.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../application/session_controller.dart';
import '../domain/model/access_failure.dart';
import 'access_messages.dart';

import 'package:embed_shared/ui/widgets/notice_banner.dart';

/// El PIN propio: el actual y el nuevo, o solo el nuevo si aún no tiene ninguno
/// ([firstPin]). Se cierra con `true` si se ha guardado.
class ChangePinDialog extends ConsumerStatefulWidget {
  const ChangePinDialog({required this.firstPin, super.key});

  /// Quien tiene la sesión aún no tiene PIN: no hay uno actual que teclear.
  final bool firstPin;

  @override
  ConsumerState<ChangePinDialog> createState() => _ChangePinDialogState();
}

class _ChangePinDialogState extends ConsumerState<ChangePinDialog> {
  // Formato de un PIN en el contrato (PinChangeRequest): de 4 a 6 dígitos.
  static final _pinFormat = RegExp(r'^[0-9]{4,6}$');
  static const _maxLength = 6;

  final _current = TextEditingController();
  final _next = TextEditingController();
  bool _busy = false;
  bool _invalid = false;
  String? _failure;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    if ((!widget.firstPin && !_pinFormat.hasMatch(_current.text)) ||
        !_pinFormat.hasMatch(_next.text)) {
      setState(() => _invalid = true);
      return;
    }
    setState(() {
      _busy = true;
      _invalid = false;
      _failure = null;
    });
    try {
      await ref
          .read(sessionControllerProvider.notifier)
          .changeOwnPin(
            currentPin: widget.firstPin ? null : _current.text,
            newPin: _next.text,
          );
      navigator.pop(true);
    } on AccessFailure catch (failure) {
      if (mounted) {
        setState(() {
          _busy = false;
          _failure = accessFailureText(l10n, failure);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final failure = _failure;
    return AlertDialog(
      title: Text(widget.firstPin ? l10n.setPinAction : l10n.changePinAction),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!widget.firstPin) ...[
              _PinField(
                controller: _current,
                label: l10n.changePinCurrent,
                enabled: !_busy,
                maxLength: _maxLength,
              ),
              const SizedBox(height: 16),
            ],
            _PinField(
              controller: _next,
              label: widget.firstPin ? l10n.setPinNew : l10n.changePinNew,
              enabled: !_busy,
              maxLength: _maxLength,
              helper: l10n.changePinFormat,
              error: _invalid ? l10n.changePinFormat : null,
            ),
            if (failure != null) ...[
              const SizedBox(height: 16),
              NoticeBanner(text: failure),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _busy ? null : _save,
          child: Text(l10n.changePinSave),
        ),
      ],
    );
  }
}

class _PinField extends StatelessWidget {
  const _PinField({
    required this.controller,
    required this.label,
    required this.enabled,
    required this.maxLength,
    this.helper,
    this.error,
  });

  final TextEditingController controller;
  final String label;
  final bool enabled;
  final int maxLength;
  final String? helper;
  final String? error;

  @override
  Widget build(BuildContext context) {
    return FieldNudge(
      child: TextField(
        controller: controller,
        enabled: enabled,
        obscureText: true,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(maxLength),
        ],
        decoration: InputDecoration(
          labelText: label,
          helperText: helper,
          errorText: error,
        ),
      ),
    );
  }
}
