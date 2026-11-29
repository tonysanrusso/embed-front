import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';

import 'package:embed_shared/ui/app_colors.dart';

/// Teclado numérico para el PIN, con los puntos que indican cuántos dígitos van.
class PinPad extends StatelessWidget {
  const PinPad({
    required this.typed,
    required this.submitLabel,
    required this.onDigit,
    required this.onBackspace,
    required this.onSubmit,
    this.idle = false,
    super.key,
  });

  /// Longitud máxima de un PIN.
  static const maxLength = 6;

  /// Dígitos tecleados hasta ahora.
  final int typed;

  /// Lo que hace el PIN una vez tecleado: entrar, iniciar un servicio…
  final String submitLabel;

  /// `null` deja las teclas desactivadas.
  final ValueChanged<String>? onDigit;
  final VoidCallback? onBackspace;

  /// `null` deja el botón de confirmar desactivado.
  final VoidCallback? onSubmit;

  /// Aún no toca teclear: el teclado se ve en reposo, aunque sus teclas se pueden pulsar.
  final bool idle;

  static const _gap = SizedBox(width: 12, height: 12);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AnimatedOpacity(
      opacity: idle ? 0.4 : 1,
      duration: const Duration(milliseconds: 200),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExcludeSemantics(
            child: Row(
              children: [
                for (var i = 0; i < maxLength; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 14),
                    child: _Dot(filled: i < typed),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          for (final row in const [
            ['1', '2', '3'],
            ['4', '5', '6'],
            ['7', '8', '9'],
          ]) ...[
            Row(
              children: [
                for (final digit in row) ...[
                  if (digit != row.first) _gap,
                  Expanded(
                    child: _DigitKey(digit: digit, onDigit: onDigit),
                  ),
                ],
              ],
            ),
            _gap,
          ],
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 72,
                  child: IconButton(
                    onPressed: onBackspace,
                    tooltip: l10n.pinDelete,
                    color: AppColors.inkSoft,
                    iconSize: 28,
                    icon: const Icon(Icons.backspace_outlined),
                  ),
                ),
              ),
              _gap,
              Expanded(
                child: _DigitKey(digit: '0', onDigit: onDigit),
              ),
              _gap,
              Expanded(
                child: FilledButton(
                  onPressed: onSubmit,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 72),
                    padding: EdgeInsets.zero,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(Radius.circular(18)),
                    ),
                  ),
                  child: Text(submitLabel),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.filled});

  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: filled ? AppColors.accent : null,
        border: Border.all(
          color: filled ? AppColors.accent : AppColors.inkMuted,
          width: 1.5,
        ),
      ),
    );
  }
}

class _DigitKey extends StatelessWidget {
  const _DigitKey({required this.digit, required this.onDigit});

  final String digit;
  final ValueChanged<String>? onDigit;

  @override
  Widget build(BuildContext context) {
    final onDigit = this.onDigit;
    return Material(
      color: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(18)),
        side: BorderSide(color: AppColors.mist),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onDigit == null ? null : () => onDigit(digit),
        child: SizedBox(
          height: 72,
          child: Center(
            child: Text(
              digit,
              style: Theme.of(context).textTheme.headlineMedium
                  ?.copyWith(fontSize: 28),
            ),
          ),
        ),
      ),
    );
  }
}
