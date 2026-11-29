import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../application/session_controller.dart';
import '../domain/model/access_failure.dart';

/// La entrada al panel: se entra con la cuenta de la plataforma, en su gestor de
/// identidades. El panel no tiene contraseña propia.
class SignInScreen extends ConsumerWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final session = ref.watch(sessionControllerProvider);
    final signingIn = session is SigningIn;
    final notice = switch (session) {
      SignedOut(failure: final failure?) => switch (failure.reason) {
        AccessFailureReason.identityFailed => l10n.signInIdentityFailed,
        AccessFailureReason.notPanelUser => l10n.signInNotPanelUser,
        AccessFailureReason.unreachable => l10n.errorUnreachable,
        AccessFailureReason.unexpected => l10n.errorUnexpected,
      },
      SignedOut(expired: true) => l10n.signInExpired,
      _ => null,
    };
    return Scaffold(
      backgroundColor: AppColors.stone,
      body: Center(
        child: Container(
          width: 520,
          padding: const EdgeInsets.fromLTRB(36, 32, 36, 32),
          decoration: const BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.all(Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.brand, style: text.labelSmall),
              const SizedBox(height: 10),
              Text(l10n.appTitle, style: text.headlineLarge),
              const SizedBox(height: 8),
              Text(l10n.signInAbout, style: text.bodyLarge),
              const SizedBox(height: 24),
              if (notice != null) ...[
                NoticeBanner(text: notice),
                const SizedBox(height: 14),
              ],
              FilledButton(
                onPressed: signingIn
                    ? null
                    : ref.read(sessionControllerProvider.notifier).signIn,
                style: FilledButton.styleFrom(minimumSize: const Size(0, 56)),
                child: Text(signingIn ? l10n.signingIn : l10n.signIn),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
