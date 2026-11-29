import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/client_words.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/status_tag.dart';

import '../../../../core/ui/clock_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/model/agenda_entry.dart';
import '../entry_style.dart';

/// Un servicio de una cita en la columna de su profesional.
class AgendaEntryCard extends StatelessWidget {
  const AgendaEntryCard({
    required this.entry,
    required this.pixelsPerMinute,
    required this.onTap,
    super.key,
  });

  /// Por debajo de esta duración solo cabe una línea de texto.
  static const _compactBelowMinutes = 30;

  final AgendaEntry entry;
  final double pixelsPerMinute;

  /// Abre el detalle de la cita.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tone = entryTone(entry.state);
    final client =
        entry.clientName ??
        l10n.agendaWalkIn(ClientWords.of(context).singularTitle);
    final time = clockText(entry.span.start);
    final state = entryStateLabel(l10n, entry.state);
    final compact = entry.span.length < _compactBelowMinutes;

    return Semantics(
      button: true,
      label: '$time. $client. ${entry.serviceName}. $state',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: _card(l10n, tone, client, time, state, compact),
      ),
    );
  }

  Widget _card(
    AppLocalizations l10n,
    StatusTone tone,
    String client,
    String time,
    String state,
    bool compact,
  ) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: tone.card,
        border: Border.all(color: tone.cardBorder),
        borderRadius: const BorderRadius.all(Radius.circular(12)),
      ),
      child: Stack(
        children: [
          for (final wait in entry.waits)
            Positioned(
              left: 0,
              right: 0,
              top: (wait.start - entry.span.start) * pixelsPerMinute,
              height: wait.length * pixelsPerMinute,
              child: ColoredBox(
                color: AppColors.white.withValues(alpha: 0.65),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      l10n.agendaWait,
                      style: _small.copyWith(
                        fontWeight: FontWeight.w600,
                        // Sobre la tarjeta clara, el tono relleno se lee en su color de marca.
                        color: tone == StatusTone.active
                            ? AppColors.accent
                            : tone.foreground,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          Padding(
            // Una cita corta mide lo mínimo (26 px): su línea, con la etiqueta, cabe justa.
            padding: EdgeInsets.fromLTRB(10, compact ? 2 : 5, 10, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // En una columna estrecha la etiqueta no echa fuera lo demás: ocupa como
                // mucho algo más de la mitad de la línea y, si no cabe, se corta.
                LayoutBuilder(
                  builder: (context, line) => Row(
                    children: [
                      Text(
                        time,
                        style: _small.copyWith(color: AppColors.inkSoft),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: compact
                            ? Text(client, style: _name, overflow: _ellipsis)
                            : const SizedBox.shrink(),
                      ),
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: line.maxWidth * _tagShare,
                        ),
                        child: StatusTag(
                          state,
                          tone: tone,
                          small: true,
                          onCard: true,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!compact) ...[
                  Text(client, style: _name, overflow: _ellipsis),
                  Text(
                    entry.serviceName,
                    style: _small.copyWith(color: AppColors.inkSoft),
                    overflow: _ellipsis,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Lo más que puede ocupar la etiqueta de la línea.
  static const _tagShare = 0.6;

  static const _ellipsis = TextOverflow.ellipsis;
  static const _small = TextStyle(
    fontSize: 12,
    height: 1.3,
    fontFeatures: [FontFeature.tabularFigures()],
  );
  static const _name = TextStyle(
    fontSize: 14,
    height: 1.3,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );
}
