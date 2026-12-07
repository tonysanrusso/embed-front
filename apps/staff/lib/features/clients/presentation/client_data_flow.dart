import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../core/ui/widgets/flow_top_bar.dart';
import '../../../l10n/app_localizations.dart';
import '../application/clients_ports.dart';
import 'widgets/client_form_view.dart';
import 'widgets/clients_failure_text.dart';

/// Rectificar los datos de una clienta desde fuera de su sección: desde una cita cuyos
/// servicios exigen su documento y su fecha de nacimiento. Es el mismo formulario.
class ClientDataFlow extends ConsumerWidget {
  const ClientDataFlow({
    required this.clientId,
    required this.frontDesk,
    required this.onClose,
    required this.onSaved,
    super.key,
  });

  final String clientId;

  /// Quien los completa lleva la recepción. Si no, es quien la atiende: completa sus
  /// datos, pero no crea etiquetas.
  final bool frontDesk;
  final VoidCallback onClose;

  /// Se ha guardado. [complete] dice si su ficha tiene ya el documento y la fecha de
  /// nacimiento.
  final void Function({required bool complete}) onSaved;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(clientProfileProvider(clientId));
    final loaded = profile.value;
    if (loaded != null) {
      return ClientFormView(
        editing: loaded,
        canCreateTags: frontDesk,
        onClose: onClose,
        onSaved: (_) async {
          // La ficha ya se ha dado por caducada al guardar: se lee como ha quedado.
          final saved = await ref.read(clientProfileProvider(clientId).future);
          onSaved(complete: saved.fullRegistration);
        },
        // Al rectificar no se avisa de duplicados: no hay otra ficha que abrir.
        onOpenExisting: (_) {},
      );
    }
    return Material(
      color: AppColors.stone,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FlowTopBar(
            icon: Icons.close,
            tooltip: l10n.clientFormClose,
            onPressed: onClose,
            title: l10n.clientFormEditTitle,
          ),
          Expanded(
            child: Center(
              child: profile.hasError
                  ? Text(
                      clientsFailureText(
                        l10n,
                        profile.error,
                        fallback: l10n.clientLoadError,
                      ),
                      style: Theme.of(context).textTheme.bodyLarge,
                    )
                  : const CircularProgressIndicator(),
            ),
          ),
        ],
      ),
    );
  }
}
