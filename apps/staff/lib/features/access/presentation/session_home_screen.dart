import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/model/employee_role.dart';
import '../domain/model/own_center.dart';
import '../domain/model/session_employee.dart';
import 'change_pin_dialog.dart';

/// Lo propio de quien tiene la sesión: quién es, con qué roles y permisos, el cambio de su
/// PIN y su horario. Es el apartado «Tu cuenta» de Ajustes.
class SessionHomeScreen extends StatelessWidget {
  const SessionHomeScreen({
    required this.employee,
    required this.center,
    required this.schedule,
    super.key,
  });

  final SessionEmployee employee;
  final OwnCenter center;

  /// Su horario, semana a semana: lo pone el marco de la app.
  final Widget schedule;

  Future<void> _changePin(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final firstPin = !employee.hasPin;
    final changed = await showDialog<bool>(
      context: context,
      builder: (_) => ChangePinDialog(firstPin: firstPin),
    );
    if (changed ?? false) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(firstPin ? l10n.setPinDone : l10n.changePinDone),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final badges = [
      for (final role in EmployeeRole.values)
        if (employee.roles.contains(role)) _roleName(l10n, role),
      if (employee.clinicalPermission)
        center.clinicalRecord
            ? l10n.permissionClinical
            : l10n.permissionDocuments,
      if (employee.schedulingPermission) l10n.permissionScheduling,
      if (employee.chargingPermission) l10n.permissionCharging,
    ];
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(center.tradeName.toUpperCase(), style: text.labelSmall),
          const SizedBox(height: 8),
          Text(l10n.homeGreeting(employee.fullName), style: text.headlineLarge),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final badge in badges) _Badge(label: badge)],
          ),
          const SizedBox(height: 32),
          if (!employee.hasPin) ...[
            Text(l10n.setPinHint, style: text.bodyMedium),
            const SizedBox(height: 12),
          ],
          OutlinedButton(
            onPressed: () => _changePin(context),
            child: Text(
              employee.hasPin ? l10n.changePinAction : l10n.setPinAction,
            ),
          ),
          const SizedBox(height: 36),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: schedule,
          ),
        ],
      ),
    );
  }

  static String _roleName(AppLocalizations l10n, EmployeeRole role) =>
      switch (role) {
        EmployeeRole.admin => l10n.roleAdmin,
        EmployeeRole.reception => l10n.roleReception,
        EmployeeRole.professional => l10n.roleProfessional,
      };
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: const BoxDecoration(
        color: AppColors.mist,
        borderRadius: BorderRadius.all(Radius.circular(999)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.inkSoft,
        ),
      ),
    );
  }
}
