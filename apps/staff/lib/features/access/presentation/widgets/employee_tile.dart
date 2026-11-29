import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/model/pin_employee.dart';
import '../../../../core/ui/widgets/initials_avatar.dart';

/// Una persona del centro en la pantalla de PIN. Se toca para elegirla.
class EmployeeTile extends StatelessWidget {
  const EmployeeTile({
    required this.employee,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final PinEmployee employee;
  final bool selected;

  /// `null` la deja desactivada.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Material(
      color: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Radius.circular(18)),
        side: BorderSide(
          color: selected ? AppColors.accent : AppColors.mist,
          width: 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: employee.hasPin ? onTap : null,
        child: Container(
          constraints: const BoxConstraints(minHeight: 76),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              InitialsAvatar(name: employee.fullName, size: 44),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(employee.fullName, style: text.titleMedium),
                    if (!employee.hasPin)
                      Text(l10n.pinWithoutPin, style: text.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
