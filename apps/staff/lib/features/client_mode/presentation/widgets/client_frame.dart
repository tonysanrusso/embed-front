import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../core/ui/widgets/fit_or_scroll.dart';

import 'package:embed_shared/ui/widgets/notice_banner.dart';

import '../../../../l10n/app_localizations.dart';
import 'client_buttons.dart';

/// El marco de cada paso del modo clienta: de qué centro es, por qué paso va y cómo
/// devolver la tablet. No enseña nada más de la app.
class ClientFrame extends StatelessWidget {
  const ClientFrame({
    required this.centerName,
    required this.step,
    required this.total,
    required this.notice,
    required this.onReturn,
    required this.child,
    super.key,
  });

  final String centerName;

  /// El paso en el que está, contando desde uno, y cuántos son.
  final int step;
  final int total;

  /// Por qué no se ha podido guardar lo último, ya escrito; `null` si todo va bien.
  final String? notice;

  /// La clienta devuelve la tablet sin haber acabado.
  final VoidCallback onReturn;
  final Widget child;

  // El alto para el que están compuestos los pasos: el que deja libre una tablet en
  // horizontal sin teclado.
  static const _stepHeight = 600.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final notice = this.notice;
    return Material(
      color: AppColors.stone,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(56, 36, 56, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    centerName.toUpperCase(),
                    style: text.labelSmall?.copyWith(
                      fontSize: 13,
                      letterSpacing: 2.3,
                    ),
                  ),
                ),
                Text(
                  l10n.clientStepOf(step, total),
                  style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(width: 12),
                ExcludeSemantics(
                  child: Row(
                    children: [
                      for (var i = 1; i <= total; i++)
                        Container(
                          width: 48,
                          height: 6,
                          margin: const EdgeInsets.only(left: 6),
                          decoration: BoxDecoration(
                            color: i <= step
                                ? AppColors.accent
                                : AppColors.line,
                            borderRadius: const BorderRadius.all(
                              Radius.circular(3),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child: FitOrScroll(minHeight: _stepHeight, child: child),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                OutlinedButton.icon(
                  onPressed: onReturn,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    side: const BorderSide(color: AppColors.line),
                    foregroundColor: AppColors.inkSoft,
                  ),
                  icon: const Icon(Icons.lock_outline, size: 18),
                  label: Text(
                    l10n.clientReturn,
                    style: ClientButtons.quietLabel,
                  ),
                ),
                if (notice != null) ...[
                  const SizedBox(width: 16),
                  Expanded(child: NoticeBanner(text: notice)),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
