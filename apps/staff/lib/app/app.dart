import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_theme.dart';
import 'package:embed_shared/ui/widgets/tap_outside_unfocus.dart';

import '../core/ui/client_words.dart';
import '../features/access/application/session_controller.dart';
import '../features/access/application/session_state.dart';
import '../features/access/presentation/session_gate.dart';
import '../l10n/app_localizations.dart';
import 'landscape_only.dart';
import 'shell/app_shell.dart';
import 'stay_on_back.dart';

/// Los textos de la app y los de los componentes (teclado, diálogos, fechas), en el idioma
/// de la app. La lista que genera `gen-l10n` aún apunta a los delegados antiguos del
/// framework, que ya no cubren los componentes de material_ui.
const appLocalizationsDelegates = <LocalizationsDelegate<Object?>>[
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
];

/// La app del personal.
class EmbedApp extends ConsumerWidget {
  const EmbedApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Cómo llama a quien atiende el centro de la sesión. Va por encima de todas las
    // pantallas, también de los diálogos; sin sesión, la app usa la forma genérica.
    final term = switch (ref.watch(sessionControllerProvider)) {
      SessionOpen(:final center) => center.clientTerm,
      PinRequired(:final center?) => center.clientTerm,
      _ => null,
    };
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) {
        // Tocar fuera de un campo cierra el teclado, en toda la app.
        final app = TapOutsideUnfocus(child: LandscapeOnly(child: child!));
        return term == null
            ? app
            : ClientNounScope(
                noun: ClientNoun(
                  singular: term.singular,
                  plural: term.plural,
                  feminine: term.feminine,
                ),
                child: app,
              );
      },
      home: StayOnBack(
        child: SessionGate(
          appBuilder: (employee, center, locked) =>
              AppShell(employee: employee, center: center, locked: locked),
        ),
      ),
    );
  }
}
