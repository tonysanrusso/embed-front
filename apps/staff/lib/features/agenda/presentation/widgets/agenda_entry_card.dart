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

  /// Lo que tiene que medir de alto para que quepan dos líneas de texto, o las tres.
  /// Con menos solo cabe una. Depende de lo que mide, no de lo que dura: la rejilla de la
  /// semana es más apretada que la del día.
  static const _twoLines = 46.0;
  static const _threeLines = 62.0;

  final AgendaEntry entry;
  final double pixelsPerMinute;

  /// Abre el detalle de la cita.
  final VoidCallback onTap;

  /// El servicio y, en la columna de un espacio, quién lo hace.
  String get _what => switch (entry.professionalName) {
    null => entry.serviceName,
    final who => '${entry.serviceName} · $who',
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tone = entryTone(entry.state);
    final client =
        entry.clientName ??
        l10n.agendaWalkIn(ClientWords.of(context).singularTitle);
    final time = clockText(entry.span.start);
    final state = entryStateLabel(l10n, entry.state);

    return Semantics(
      button: true,
      label: '$time. $client. $_what. $state',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: LayoutBuilder(
          builder: (context, box) => _card(
            l10n,
            tone,
            client,
            time,
            state,
            lines: box.maxHeight < _twoLines
                ? 1
                : box.maxHeight < _threeLines
                ? 2
                : 3,
          ),
        ),
      ),
    );
  }

  /// [lines]: cuántas líneas de texto caben. Con una, la hora, el nombre y la etiqueta van
  /// juntos; con dos, el nombre baja; con tres, cabe además el servicio.
  Widget _card(
    AppLocalizations l10n,
    StatusTone tone,
    String client,
    String time,
    String state, {
    required int lines,
  }) {
    final compact = lines == 1;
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
                // En una sola línea la etiqueta comparte el sitio con el nombre: ocupa como
                // mucho algo más de la mitad y, si no cabe, se corta. Con el nombre abajo,
                // todo lo que queda junto a la hora es suyo: en la columna estrecha de la
                // semana, la mitad no le llegaba.
                LayoutBuilder(
                  builder: (context, line) => Row(
                    children: [
                      Text(
                        time,
                        style: _small.copyWith(color: AppColors.inkSoft),
                      ),
                      const SizedBox(width: 6),
                      if (compact) ...[
                        Expanded(
                          child: Text(
                            client,
                            style: _name,
                            overflow: _ellipsis,
                          ),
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
                      ] else
                        Expanded(
                          child: Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: StatusTag(
                              state,
                              tone: tone,
                              small: true,
                              onCard: true,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (!compact) Text(client, style: _name, overflow: _ellipsis),
                if (lines > 2)
                  Text(
                    _what,
                    style: _small.copyWith(color: AppColors.inkSoft),
                    overflow: _ellipsis,
                  ),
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
