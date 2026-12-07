import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/nav_group_label.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/access/domain/model/panel_user.dart';
import '../../features/centers/presentation/centers_screen.dart';
import '../../features/offering/presentation/base_catalog_screen.dart';
import '../../features/offering/presentation/base_texts_screen.dart';
import '../../features/offering/presentation/center_types_screen.dart';
import '../../features/offering/presentation/vocabulary_screen.dart';
import '../../features/platform/presentation/app_versions_screen.dart';
import '../../features/platform/presentation/panel_team_screen.dart';
import '../../l10n/app_localizations.dart';

/// Una sección del panel. Tras los centros van las de lo que la plataforma les ofrece.
enum PanelSection {
  centers,
  centerTypes,
  vocabulary,
  baseCatalog,
  baseTexts,
  appVersion,

  /// Quién entra al panel: solo la ve un superadmin.
  panelTeam,
}

/// El marco del panel: a la izquierda, sus secciones y quién tiene la sesión; a la derecha,
/// la sección elegida. Compone las funcionalidades, que no se conocen entre sí.
class PanelShell extends StatefulWidget {
  const PanelShell({required this.user, required this.onSignOut, super.key});

  final PanelUser user;
  final VoidCallback onSignOut;

  @override
  State<PanelShell> createState() => _PanelShellState();
}

class _PanelShellState extends State<PanelShell> {
  PanelSection _section = PanelSection.centers;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.stone,
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: 240,
            color: AppColors.graphite,
            padding: const EdgeInsets.fromLTRB(16, 28, 16, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 18),
                  child: Text(
                    l10n.brand,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 2.4,
                      color: AppColors.stone,
                    ),
                  ),
                ),
                for (final section in PanelSection.values)
                  if (section != PanelSection.panelTeam ||
                      widget.user.superadmin) ...[
                    // La primera de las que dicen qué se ofrece a los centros lleva el rótulo.
                    if (section == PanelSection.centerTypes)
                      NavGroupLabel(l10n.navOffered, onDark: true),
                    // Y la última, la de la propia app.
                    if (section == PanelSection.appVersion)
                      NavGroupLabel(l10n.navApp, onDark: true),
                    if (section == PanelSection.panelTeam)
                      NavGroupLabel(l10n.navPanel, onDark: true),
                    _NavItem(
                      label: switch (section) {
                        PanelSection.centers => l10n.sectionCenters,
                        PanelSection.centerTypes => l10n.sectionCenterTypes,
                        PanelSection.vocabulary => l10n.sectionVocabulary,
                        PanelSection.baseCatalog => l10n.sectionBaseCatalog,
                        PanelSection.baseTexts => l10n.sectionBaseTexts,
                        PanelSection.appVersion => l10n.sectionAppVersion,
                        PanelSection.panelTeam => l10n.sectionPanelTeam,
                      },
                      selected: _section == section,
                      onTap: () => setState(() => _section = section),
                    ),
                  ],
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.user.fullName,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.white,
                        ),
                      ),
                      Text(
                        widget.user.superadmin
                            ? l10n.roleSuperadmin
                            : l10n.roleSupport,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.onGraphiteMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton(
                    onPressed: widget.onSignOut,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.white,
                    ),
                    child: Text(l10n.signOut),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: switch (_section) {
              PanelSection.centers => CentersScreen(
                superadmin: widget.user.superadmin,
              ),
              PanelSection.centerTypes => const CenterTypesScreen(),
              PanelSection.vocabulary => const VocabularyScreen(),
              PanelSection.baseCatalog => const BaseCatalogScreen(),
              PanelSection.baseTexts => const BaseTextsScreen(),
              PanelSection.appVersion => AppVersionsScreen(
                superadmin: widget.user.superadmin,
              ),
              PanelSection.panelTeam => PanelTeamScreen(
                currentUserId: widget.user.id,
              ),
            },
          ),
        ],
      ),
    );
  }
}

/// Una sección en la lista de la izquierda.
class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(12));
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.graphiteRaised : AppColors.graphite,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                color: selected ? AppColors.white : AppColors.mist,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
