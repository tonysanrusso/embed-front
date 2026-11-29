import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../l10n/app_localizations.dart';
import 'client_buttons.dart';

/// El final del modo clienta: le da las gracias y le pide que devuelva la tablet. Es
/// oscura para que se vea de lejos que ya ha acabado, y no deja pasar a nada más: quien
/// sigue es el personal, con su PIN.
class ClientDoneView extends StatelessWidget {
  const ClientDoneView({
    required this.centerName,
    required this.firstName,
    required this.declined,
    required this.onStaff,
    super.key,
  });

  final String centerName;
  final String firstName;

  /// Ha dejado algo sin aceptar: no se le dice que «ya está todo».
  final bool declined;

  /// Quien toca es del personal: pasa a la pantalla de PIN.
  final VoidCallback onStaff;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Material(
      color: AppColors.graphite,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(56, 40, 56, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              centerName.toUpperCase(),
              style: text.labelSmall?.copyWith(
                fontSize: 13,
                letterSpacing: 2.3,
                color: AppColors.onGraphiteMuted,
              ),
            ),
            const Spacer(),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    liveRegion: true,
                    child: Text(
                      l10n.clientDoneTitle(firstName),
                      style: text.headlineLarge?.copyWith(
                        fontSize: 72,
                        height: 1.05,
                        letterSpacing: -1.4,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    declined
                        ? l10n.clientDoneDeclinedBody
                        : l10n.clientDoneBody,
                    style: text.headlineMedium?.copyWith(
                      height: 1.35,
                      color: AppColors.mist,
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.clientDoneLocked,
                    style: text.bodyMedium?.copyWith(
                      color: AppColors.onGraphiteMuted,
                    ),
                  ),
                ),
                const SizedBox(width: 24),
                OutlinedButton(
                  onPressed: onStaff,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 64),
                    padding: const EdgeInsets.symmetric(horizontal: 36),
                    side: const BorderSide(color: AppColors.white, width: 1.5),
                    foregroundColor: AppColors.white,
                  ),
                  child: Text(
                    l10n.clientStaff,
                    style: ClientButtons.secondaryLabel,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
