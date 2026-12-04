import 'package:embed_shared/ui/widgets/nudge.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/this_device.dart';
import '../../../l10n/app_localizations.dart';
import '../application/session_controller.dart';
import '../domain/model/access_failure.dart';
import 'access_messages.dart';
import 'widgets/brand_panel.dart';

import 'package:embed_shared/ui/widgets/notice_banner.dart';

/// Primera pantalla de un dispositivo sin vincular: una administradora le pone nombre y
/// lo vincula a su centro con su cuenta.
class LinkDeviceScreen extends ConsumerStatefulWidget {
  const LinkDeviceScreen({required this.unlinkedByCenter, super.key});

  /// El dispositivo estaba vinculado y el centro lo ha desvinculado.
  final bool unlinkedByCenter;

  @override
  ConsumerState<LinkDeviceScreen> createState() => _LinkDeviceScreenState();
}

class _LinkDeviceScreenState extends ConsumerState<LinkDeviceScreen> {
  // Longitud máxima del nombre de un dispositivo en el contrato (DeviceLinkRequest).
  static const _maxNameLength = 80;

  final _name = TextEditingController();
  bool _busy = false;
  String? _nameError;
  String? _failure;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _link() async {
    final l10n = AppLocalizations.of(context);
    final name = _name.text.trim();
    if (name.isEmpty || name.length > _maxNameLength) {
      setState(() => _nameError = l10n.linkDeviceNameRequired);
      return;
    }
    setState(() {
      _busy = true;
      _nameError = null;
      _failure = null;
    });
    try {
      await ref.read(sessionControllerProvider.notifier).linkDevice(name);
    } on AccessFailure catch (failure) {
      if (mounted) {
        setState(() => _failure = accessFailureText(l10n, failure));
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final failure = _failure;
    // En la versión web no es una tablet lo que se vincula.
    final device = ref.watch(thisDeviceProvider).name;
    return Scaffold(
      body: Row(
        children: [
          const BrandPanel(),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(56),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.unlinkedByCenter) ...[
                        NoticeBanner(text: l10n.noticeDeviceUnlinked(device)),
                        const SizedBox(height: 24),
                      ],
                      Text(l10n.linkTitle(device), style: text.headlineLarge),
                      const SizedBox(height: 12),
                      Text(l10n.linkBody(device), style: text.bodyLarge),
                      const SizedBox(height: 32),
                      FieldNudge(
                        child: TextField(
                          controller: _name,
                          enabled: !_busy,
                          maxLength: _maxNameLength,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _link(),
                          decoration: InputDecoration(
                            labelText: l10n.linkDeviceNameLabel(device),
                            hintText: l10n.linkDeviceNameHint(device),
                            errorText: _nameError,
                            counterText: '',
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      if (failure != null) ...[
                        NoticeBanner(text: failure),
                        const SizedBox(height: 24),
                      ],
                      FilledButton(
                        onPressed: _busy ? null : _link,
                        child: Text(l10n.linkAction),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
