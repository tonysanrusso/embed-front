import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/nav_group_label.dart';

import '../../../core/ui/unsaved_changes.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/model/center_setup.dart';
import '../domain/model/screen_lock.dart';
import 'widgets/activity_pane.dart';
import 'widgets/booking_rules_pane.dart';
import 'widgets/business_pane.dart';
import 'widgets/cash_settings_pane.dart';
import 'widgets/catalog_pane.dart';
import 'widgets/client_import_pane.dart';
import 'widgets/clinical_accesses_pane.dart';
import 'widgets/data_exports_pane.dart';
import 'widgets/devices_pane.dart';
import 'widgets/documents_pane.dart';
import 'widgets/messages_pane.dart';
import 'widgets/reports_pane.dart';
import 'widgets/resources_pane.dart';
import 'widgets/schedule_pane.dart';
import 'widgets/setup_pane.dart';
import 'widgets/team_pane.dart';

/// Un apartado de Ajustes.
enum _Section {
  account,
  setup,
  business,
  schedule,
  team,
  resources,
  catalog,
  documents,
  messages,
  bookingRules,
  cash,
  devices,
  data,
  clientImport,
  clinicalAccesses,
  activity,
  reports,
}

/// Ajustes: los apartados a la izquierda y, a la derecha, el que se ha elegido. «Tu cuenta»
/// la tiene todo el mundo; la configuración del centro, solo una administradora, así que
/// a los demás se les enseña su cuenta sin lista.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    required this.account,
    required this.admin,
    required this.onBusinessChanged,
    required this.screenLock,
    required this.onScreenLockChanged,
    required this.onScheduleChanged,
    required this.clinicalRecord,
    required this.clinicalPhotos,
    required this.onTeamChanged,
    required this.currency,
    required this.onCatalogChanged,
    required this.onPaymentMethodsChanged,
    required this.dataExportsVisits,
    required this.setupVisits,
    required this.accountVisits,
    super.key,
  });

  /// Lo propio de quien tiene la sesión: quién es y el cambio de su PIN.
  final Widget account;

  /// Quien mira es administradora: configura el centro.
  final bool admin;

  /// Han cambiado los datos del negocio: su nombre se enseña en más sitios.
  final VoidCallback onBusinessChanged;

  /// Cuándo vuelven las tablets del centro a la pantalla de PIN.
  final ScreenLock screenLock;

  /// Se ha cambiado: el centro se vuelve a leer para que esta tablet lo aplique ya.
  final VoidCallback onScreenLockChanged;

  /// Ha cambiado cuándo abre el centro: la agenda lo tenía leído.
  final VoidCallback onScheduleChanged;

  /// El centro lleva ficha clínica: la ficha de una empleada pregunta si la ve.
  final bool clinicalRecord;

  /// El centro guarda fotos de las sesiones: un servicio puede pedirlas.
  final bool clinicalPhotos;

  /// Ha cambiado alguien del equipo: la agenda pinta a quien atiende.
  final VoidCallback onTeamChanged;

  /// La moneda del centro, en la que van los precios del catálogo.
  final String currency;

  /// Ha cambiado el catálogo: la caja tiene leídos los productos.
  final VoidCallback onCatalogChanged;

  /// Ha cambiado con qué se puede pagar en el centro.
  final VoidCallback onPaymentMethodsChanged;

  /// Cuántas veces se ha pedido, desde otra sección, ver la copia de los datos: cada vez
  /// que crece se abre ese apartado.
  final int dataExportsVisits;

  /// Cuántas veces se ha pedido ir a la puesta en marcha: cada vez que crece se abre ese
  /// apartado.
  final int setupVisits;

  /// Cuántas veces se ha pedido, desde otra sección, ver lo de la propia cuenta (el
  /// horario de quien mira): cada vez que crece se abre ese apartado.
  final int accountVisits;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  _Section _section = _Section.account;

  /// Cambia de apartado. Si en el que se deja hay cambios sin guardar, pregunta antes.
  Future<void> _go(_Section section) async {
    if (section == _section) {
      return;
    }
    final leave = await _unsaved.currentState?.confirmLeave() ?? true;
    if (leave && mounted) {
      setState(() => _section = section);
    }
  }

  final _unsaved = GlobalKey<UnsavedChangesScopeState>();

  @override
  void didUpdateWidget(SettingsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.dataExportsVisits != oldWidget.dataExportsVisits) {
      _section = _Section.data;
    }
    if (widget.setupVisits != oldWidget.setupVisits) {
      _section = _Section.setup;
    }
    if (widget.accountVisits != oldWidget.accountVisits) {
      _section = _Section.account;
    }
  }

  @override
  Widget build(BuildContext context) =>
      UnsavedChangesScope(key: _unsaved, child: _body(context));

  Widget _body(BuildContext context) {
    if (!widget.admin) {
      return widget.account;
    }
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final groups = [
      (l10n.settingsGroupYou, [_Section.account]),
      (
        l10n.settingsGroupCenter,
        [
          _Section.setup,
          _Section.business,
          _Section.schedule,
          _Section.team,
          _Section.resources,
          _Section.catalog,
          _Section.documents,
          _Section.messages,
        ],
      ),
      (l10n.settingsGroupRules, [_Section.bookingRules, _Section.cash]),
      (
        l10n.settingsGroupSecurity,
        [
          _Section.devices,
          _Section.data,
          _Section.clientImport,
          // Sin ficha clínica no hay accesos que registrar.
          if (widget.clinicalRecord) _Section.clinicalAccesses,
          _Section.activity,
        ],
      ),
      (l10n.settingsGroupReports, [_Section.reports]),
    ];
    // Un apartado que no esté en la lista no se puede abrir, y el compilador no avisa.
    assert(
      groups.expand((group) => group.$2).toSet().length ==
          _Section.values.length - (widget.clinicalRecord ? 0 : 1),
      'Hay un apartado de Ajustes que no está en ningún grupo de la lista',
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          width: 340,
          decoration: const BoxDecoration(
            color: AppColors.white,
            border: BorderDirectional(end: BorderSide(color: AppColors.line)),
          ),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 32, 16, 24),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: Text(l10n.sectionSettings, style: text.headlineLarge),
              ),
              for (final (name, sections) in groups) ...[
                NavGroupLabel(name, first: name == groups.first.$1),
                for (final section in sections)
                  _SectionRow(
                    label: switch (section) {
                      _Section.account => l10n.settingsAccount,
                      _Section.setup => l10n.settingsSetup,
                      _Section.business => l10n.settingsBusiness,
                      _Section.schedule => l10n.settingsSchedule,
                      _Section.team => l10n.settingsTeam,
                      _Section.resources => l10n.settingsResources,
                      _Section.catalog => l10n.settingsCatalog,
                      _Section.documents => l10n.settingsDocuments,
                      _Section.messages => l10n.settingsMessages,
                      _Section.bookingRules => l10n.settingsBookingRules,
                      _Section.cash => l10n.settingsCash,
                      _Section.devices => l10n.settingsDevices,
                      _Section.data => l10n.settingsData,
                      _Section.clientImport => l10n.settingsImport,
                      _Section.clinicalAccesses => l10n.settingsAccesses,
                      _Section.activity => l10n.settingsActivity,
                      _Section.reports => l10n.settingsReports,
                    },
                    selected: _section == section,
                    onTap: () => _go(section),
                  ),
              ],
            ],
          ),
        ),
        Expanded(
          child: switch (_section) {
            _Section.account => widget.account,
            _Section.setup => SetupPane(
              // Cada paso se hace en su apartado de siempre.
              open: {
                SetupStep.businessData: () => _go(_Section.business),
                SetupStep.centerType: () => _go(_Section.business),
                SetupStep.openingHours: () => _go(_Section.schedule),
                SetupStep.resources: () => _go(_Section.resources),
                SetupStep.catalog: () => _go(_Section.catalog),
                SetupStep.team: () => _go(_Section.team),
                SetupStep.documents: () => _go(_Section.documents),
                SetupStep.cash: () => _go(_Section.cash),
                SetupStep.privacyPolicy: () => _go(_Section.documents),
              },
              currency: widget.currency,
              onCatalogChanged: widget.onCatalogChanged,
            ),
            _Section.business => BusinessPane(
              onSaved: widget.onBusinessChanged,
            ),
            _Section.schedule => SchedulePane(
              onChanged: widget.onScheduleChanged,
            ),
            _Section.team => TeamPane(
              clinicalRecord: widget.clinicalRecord,
              onChanged: widget.onTeamChanged,
            ),
            _Section.resources => const ResourcesPane(),
            _Section.catalog => CatalogPane(
              currency: widget.currency,
              clinicalRecord: widget.clinicalRecord,
              clinicalPhotos: widget.clinicalPhotos,
              onChanged: widget.onCatalogChanged,
            ),
            _Section.documents => DocumentsPane(
              clinicalRecord: widget.clinicalRecord,
              clinicalPhotos: widget.clinicalPhotos,
            ),
            _Section.messages => const MessagesPane(),
            _Section.bookingRules => BookingRulesPane(
              clinicalRecord: widget.clinicalRecord,
              clinicalPhotos: widget.clinicalPhotos,
              currency: widget.currency,
            ),
            _Section.cash => CashSettingsPane(
              currency: widget.currency,
              onMethodsChanged: widget.onPaymentMethodsChanged,
            ),
            _Section.devices => DevicesPane(
              screenLock: widget.screenLock,
              onScreenLockChanged: widget.onScreenLockChanged,
            ),
            _Section.data => const DataExportsPane(),
            _Section.clientImport => const ClientImportPane(),
            _Section.clinicalAccesses => const ClinicalAccessesPane(),
            _Section.activity => const ActivityPane(),
            _Section.reports => const ReportsPane(),
          },
        ),
      ],
    );
  }
}

/// Un apartado en la lista.
class _SectionRow extends StatelessWidget {
  const _SectionRow({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    const radius = BorderRadius.all(Radius.circular(12));
    return Material(
      color: selected ? AppColors.mist : AppColors.white,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          alignment: AlignmentDirectional.centerStart,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Text(
            label,
            style: selected
                ? text.titleMedium
                : text.bodyLarge?.copyWith(color: AppColors.ink),
          ),
        ),
      ),
    );
  }
}
