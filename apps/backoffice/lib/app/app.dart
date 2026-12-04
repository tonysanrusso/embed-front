import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:embed_shared/ui/app_theme.dart';
import 'package:embed_shared/ui/widgets/tap_outside_unfocus.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/access/application/session_controller.dart';
import '../features/access/presentation/sign_in_screen.dart';
import '../l10n/app_localizations.dart';
import 'shell/panel_shell.dart';

/// Los textos del panel y los de los componentes (teclado, diálogos, fechas), en su idioma.
/// La lista que genera `gen-l10n` aún apunta a los delegados antiguos del framework, que
/// ya no cubren los componentes de material_ui.
const panelLocalizationsDelegates = <LocalizationsDelegate<Object?>>[
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
];

/// El panel de plataforma: sin sesión, la pantalla de entrada; con ella, el panel.
class PanelApp extends ConsumerWidget {
  const PanelApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionControllerProvider);
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      localizationsDelegates: panelLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      // Tocar fuera de un campo le quita el foco, también en una pantalla táctil.
      builder: (context, child) => TapOutsideUnfocus(child: child!),
      home: switch (session) {
        SignedIn(:final user) => PanelShell(
          user: user,
          onSignOut: ref.read(sessionControllerProvider.notifier).signOut,
        ),
        _ => const SignInScreen(),
      },
    );
  }
}
