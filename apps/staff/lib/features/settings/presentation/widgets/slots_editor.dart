import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/widgets/add_button.dart';
import 'package:embed_shared/ui/app_colors.dart';

import '../../../../core/ui/clock_text.dart';
import '../../../../core/ui/pickers/time_picker.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/model/week_hours.dart';

/// Los tramos en los que abre un día: cada hora se cambia al tocarla, y se puede añadir
/// otro tramo (horario partido) o quitar el que sobre.
class SlotsEditor extends ConsumerWidget {
  const SlotsEditor({
    required this.slots,
    required this.onChanged,
    required this.enabled,
    super.key,
  });

  /// Con más tramos en un día, la fila deja de leerse.
  static const _maxSlots = 3;

  final List<OpeningSlot> slots;
  final ValueChanged<List<OpeningSlot>> onChanged;
  final bool enabled;

  Future<void> _pick(
    BuildContext context,
    WidgetRef ref,
    int index, {
    required bool opening,
  }) async {
    final slot = slots[index];
    final picked = await ref.read(timePickerProvider)(
      context,
      opening ? slot.opens : slot.closes,
    );
    if (picked == null) {
      return;
    }
    onChanged([
      for (final (position, other) in slots.indexed)
        if (position != index)
          other
        else
          OpeningSlot(
            opens: opening ? picked : slot.opens,
            closes: opening ? slot.closes : picked,
          ),
    ]);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final extra = slots.length < _maxSlots ? slotsWithExtra(slots) : null;
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final (index, slot) in slots.indexed)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _TimeButton(
                minute: slot.opens,
                tooltip: l10n.scheduleOpensAt,
                onPressed: enabled
                    ? () => _pick(context, ref, index, opening: true)
                    : null,
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6),
                child: Text('–'),
              ),
              _TimeButton(
                minute: slot.closes,
                tooltip: l10n.scheduleClosesAt,
                onPressed: enabled
                    ? () => _pick(context, ref, index, opening: false)
                    : null,
              ),
              // El único tramo no se quita: un día abierto abre alguna hora.
              if (slots.length > 1)
                IconButton(
                  tooltip: l10n.scheduleRemoveSlot,
                  icon: const Icon(Icons.close, size: 20),
                  onPressed: enabled
                      ? () => onChanged([
                          for (final (position, other) in slots.indexed)
                            if (position != index) other,
                        ])
                      : null,
                ),
            ],
          ),
        if (extra != null)
          AddButton(
            label: l10n.scheduleAddSlot,
            onPressed: enabled ? () => onChanged(extra) : null,
          ),
      ],
    );
  }
}

/// Una hora que se cambia al tocarla.
class _TimeButton extends StatelessWidget {
  const _TimeButton({
    required this.minute,
    required this.tooltip,
    required this.onPressed,
  });

  final int minute;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(84, 44),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
          side: const BorderSide(color: AppColors.line),
        ),
        child: Text(clockText(minute)),
      ),
    );
  }
}
