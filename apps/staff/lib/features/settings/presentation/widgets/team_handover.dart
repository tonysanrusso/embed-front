import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/settings_ports.dart';
import '../../application/team_editor.dart';
import '../../domain/model/settings_failure.dart';
import '../../domain/model/team_member.dart';
import 'settings_failure_text.dart';

/// Las citas por venir de alguien que deja de atender, y a quién pasárselas de una vez.
///
/// Mientras tenga citas por delante el servidor no la deja irse: aquí se ven cuántas son
/// y se pasan a otra persona. Las que no caben —la otra no hace ese servicio, o a esa
/// hora está ocupada o fuera de turno— se quedan como estaban y se dicen una a una, para
/// moverlas desde la agenda. Si no tiene ninguna, no se enseña nada.
class TeamHandover extends ConsumerStatefulWidget {
  const TeamHandover({required this.member, required this.others, super.key});

  /// De quién son las citas.
  final TeamMember member;

  /// A quién se le pueden pasar: las demás personas que atienden y siguen en el equipo.
  final List<TeamMember> others;

  @override
  ConsumerState<TeamHandover> createState() => _TeamHandoverState();
}

class _TeamHandoverState extends ConsumerState<TeamHandover> {
  String? _toId;
  bool _busy = false;
  HandoverResult? _result;
  SettingsFailure? _failure;

  Future<void> _handOver(String toId) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      _result = await ref
          .read(teamEditorProvider)
          .handOver(widget.member.id, toId);
    } on SettingsFailure catch (failure) {
      _failure = failure;
    }
    if (mounted) {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final upcoming = ref
        .watch(upcomingAppointmentsProvider(widget.member.id))
        .value;
    final result = _result;
    final failure = _failure;
    final toId = _toId;
    // Sin citas y sin nada que contar de un traspaso, no hay nada que decir.
    if ((upcoming ?? 0) == 0 && result == null) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (result != null) ...[
            Text(
              l10n.teamHandoverMoved(result.moved, result.toName),
              style: text.titleMedium,
            ),
            if (result.left.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(l10n.teamHandoverLeft(result.left.length), style: muted),
              for (final left in result.left) ...[
                const SizedBox(height: 8),
                const Divider(height: 1, color: AppColors.line),
                const SizedBox(height: 8),
                Text(
                  [
                    // En la hora del dispositivo, que es la del centro.
                    DateFormat('EEE d MMM · HH:mm', locale).format(left.at),
                    ?left.clientName,
                  ].join(' · '),
                  style: text.bodyLarge,
                ),
                Text(left.message, style: muted),
              ],
              const SizedBox(height: 10),
            ],
          ],
          if ((upcoming ?? 0) > 0) ...[
            if (result != null) const SizedBox(height: 8),
            Text(
              l10n.teamHandoverCount(upcoming!),
              style: result == null ? text.titleMedium : text.bodyLarge,
            ),
            const SizedBox(height: 4),
            if (widget.others.isEmpty)
              Text(l10n.teamHandoverNobody, style: muted)
            else ...[
              Text(l10n.teamHandoverAbout, style: muted),
              const SizedBox(height: 10),
              Text(l10n.teamHandoverTo, style: text.labelSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final other in widget.others)
                    OptionButton(
                      label: other.data.fullName,
                      selected: other.id == toId,
                      pill: true,
                      onTap: _busy
                          ? null
                          : () => setState(() => _toId = other.id),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton(
                  onPressed: _busy || toId == null
                      ? null
                      : () => _handOver(toId),
                  child: Text(l10n.teamHandoverDo),
                ),
              ),
            ],
          ],
          if (failure != null) ...[
            const SizedBox(height: 10),
            NoticeBanner(text: settingsFailureText(l10n, failure)),
          ],
        ],
      ),
    );
  }
}
