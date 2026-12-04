import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/pickers/date_picker.dart';
import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/client_words.dart';
import '../../../../core/ui/money_text.dart';
import '../../../../core/ui/widgets/segments.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/reports_editor.dart';
import '../../application/settings_ports.dart';
import '../../domain/model/report.dart';
import '../../domain/model/settings_failure.dart';
import 'labeled_button.dart';
import 'schedule_text.dart';
import 'settings_card.dart';
import 'settings_failure_text.dart';

/// El apartado «Informes»: cómo va el centro en un periodo, comparado con el tramo
/// equivalente de antes. Se elige de qué (ventas, profesionales, agenda…) y de cuándo: un
/// día, una semana o un mes, yendo hacia atrás con las flechas, o unas fechas sueltas.
/// Arriba, las cifras principales; debajo, las demás y sus tablas. Se guarda en Excel.
class ReportsPane extends ConsumerStatefulWidget {
  const ReportsPane({super.key});

  @override
  ConsumerState<ReportsPane> createState() => _ReportsPaneState();
}

class _ReportsPaneState extends ConsumerState<ReportsPane> {
  /// Cuántas filas de una tabla se enseñan de entrada.
  static const _rows = 12;

  /// Lo que separa una cifra de la de al lado.
  static const _gap = 12.0;

  /// Cuántos años atrás se puede empezar a mirar con unas fechas sueltas.
  static const _yearsBack = 5;

  ReportBlock _block = ReportBlock.sales;

  /// El periodo que se mira; `null` hasta que se elige uno: entonces es lo que va de mes.
  ReportPeriod? _period;

  /// Las tablas de las que se enseñan todas las filas, por su título.
  final _whole = <String>{};
  bool _saving = false;
  bool _saved = false;
  SettingsFailure? _failure;

  void _look(VoidCallback change) => setState(() {
    change();
    _saved = false;
    _failure = null;
  });

  Future<void> _save(ReportQuery query, String name) async {
    setState(() {
      _saving = true;
      _saved = false;
      _failure = null;
    });
    try {
      _saved = await ref
          .read(reportsEditorProvider)
          .saveExport(query, name: name);
    } on SettingsFailure catch (failure) {
      _failure = failure;
    }
    if (mounted) {
      setState(() => _saving = false);
    }
  }

  /// Cambia uno de los dos días de unas fechas sueltas.
  Future<void> _pickDay(
    ReportPeriod period,
    DateTime today, {
    required bool first,
  }) async {
    final l10n = AppLocalizations.of(context);
    final picked = await ref.read(datePickerProvider)(
      context,
      title: first ? l10n.scheduleFrom : l10n.scheduleTo,
      initial: first ? period.from : period.to,
      first: first ? DateTime(today.year - _yearsBack) : period.from,
    );
    if (picked == null || !mounted) {
      return;
    }
    // No se mira lo que aún no ha pasado.
    final day = picked.isAfter(today) ? today : picked;
    _look(
      () => _period = first
          // Un periodo no acaba antes de empezar.
          ? ReportPeriod.range(day, period.to.isBefore(day) ? day : period.to)
          : ReportPeriod.range(period.from, day),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final today = ref.watch(reportsTodayProvider);
    final day = today.value;
    final period =
        _period ??
        (day == null
            ? null
            : ReportPeriod.of(ReportSpan.month, day, today: day));
    final ReportQuery? query = period == null
        ? null
        : (block: _block, span: period.span, from: period.from, to: period.to);
    final report = query == null ? null : ref.watch(reportProvider(query));
    final loaded = report?.value;
    final failure = _failure;

    String blockName(ReportBlock block) => switch (block) {
      ReportBlock.sales => l10n.reportSales,
      ReportBlock.professionals => l10n.reportProfessionals,
      ReportBlock.agenda => l10n.reportAgenda,
      ReportBlock.clients => ClientWords.of(context).pluralTitle,
      ReportBlock.compliance => l10n.reportCompliance,
      ReportBlock.cash => l10n.reportCash,
    };

    String written(ReportUnit unit, double value) =>
        _written(l10n, locale, loaded!, unit, value);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(40, 32, 40, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(l10n.settingsReports, style: text.headlineMedium),
              ),
              if (_saved) ...[
                Text(
                  l10n.reportSaved,
                  style: text.bodyMedium?.copyWith(color: AppColors.success),
                ),
                const SizedBox(width: 12),
              ],
              OutlinedButton.icon(
                onPressed: _saving || query == null || loaded == null
                    ? null
                    : () => _save(
                        query,
                        l10n.reportFileName(
                          blockName(query.block).toLowerCase(),
                          DateFormat('yyyy-MM-dd').format(query.from),
                          DateFormat('yyyy-MM-dd').format(query.to),
                        ),
                      ),
                icon: const Icon(Icons.download_outlined, size: 20),
                label: Text(l10n.reportSave),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final block in ReportBlock.values)
                OptionButton(
                  pill: true,
                  label: blockName(block),
                  selected: _block == block,
                  onTap: () => _look(() => _block = block),
                ),
            ],
          ),
          const SizedBox(height: 18),
          if (period != null && day != null)
            _PeriodBar(
              period: period,
              today: day,
              title: _title(l10n, locale, period, day),
              // Con nombre («Esta semana»), sus fechas van debajo; si el título ya son
              // las fechas, no se repiten.
              dates:
                  period.ago(today: day) != null ||
                      period.span == ReportSpan.month
                  ? rangeLabel(locale, period.from, period.to)
                  : null,
              versus: loaded == null
                  ? null
                  : l10n.reportVersus(
                      rangeLabel(
                        locale,
                        loaded.previousFrom,
                        loaded.previousTo,
                      ),
                    ),
              onSpan: (span) => _look(
                () => _period = span == ReportSpan.range
                    // De entrada, los últimos treinta días.
                    ? ReportPeriod.range(
                        DateTime(day.year, day.month, day.day - 29),
                        day,
                      )
                    : ReportPeriod.of(span, day, today: day),
              ),
              onMove: (to) => _look(() => _period = to),
              onPickFrom: () => _pickDay(period, day, first: true),
              onPickTo: () => _pickDay(period, day, first: false),
            ),
          const SizedBox(height: 18),
          if (failure != null) ...[
            NoticeBanner(text: settingsFailureText(l10n, failure)),
            const SizedBox(height: 14),
          ],
          if (today.hasError || (report?.hasError ?? false))
            Row(
              children: [
                Expanded(child: Text(l10n.reportLoadError, style: muted)),
                TextButton(
                  onPressed: () {
                    ref.invalidate(reportsTodayProvider);
                    if (query != null) {
                      ref.invalidate(reportProvider(query));
                    }
                  },
                  child: Text(l10n.retry),
                ),
              ],
            )
          else if (loaded == null)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            )
          else ...[
            if (loaded.headlines.isNotEmpty) ...[
              // Todas de la misma altura, aunque a alguna el rótulo le ocupe dos líneas.
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (index, metric) in loaded.headlines.indexed) ...[
                      if (index > 0) const SizedBox(width: _gap),
                      Expanded(
                        child: _HeadlineCard(
                          label: metric.label,
                          value: written(metric.unit, metric.value),
                          previous: l10n.reportPrevious(
                            written(metric.unit, metric.previous),
                          ),
                          change: metric.change,
                          // Con cuatro en fila, la cifra va algo más pequeña para caber.
                          compact: loaded.headlines.length > 3,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],
            // Sin nada que contar, una línea en vez de una pared de ceros.
            if (_quiet(loaded))
              SettingsFrame(child: Text(l10n.reportQuiet, style: muted))
            else ...[
              if (loaded.details.isNotEmpty)
                SettingsFrame(
                  title: l10n.reportDetails,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _row(text, [
                        '',
                        l10n.reportNow,
                        l10n.reportBefore,
                      ], header: true),
                      for (final metric in loaded.details)
                        _row(text, [
                          metric.label,
                          written(metric.unit, metric.value),
                          written(metric.unit, metric.previous),
                        ], fadeFrom: 2),
                    ],
                  ),
                ),
              for (final table in loaded.tables) ...[
                const SizedBox(height: 14),
                SettingsFrame(
                  title: table.title.toUpperCase(),
                  child: table.rows.isEmpty
                      ? Text(l10n.reportTableEmpty, style: muted)
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _row(text, [
                              for (final column in table.columns) column.label,
                            ], header: true),
                            for (final row
                                in _whole.contains(table.title)
                                    ? table.rows
                                    : table.rows.take(_rows))
                              _row(text, [
                                for (final (index, cell) in row.indexed)
                                  _cell(
                                    l10n,
                                    locale,
                                    loaded,
                                    index < table.columns.length
                                        ? table.columns[index].unit
                                        : ReportUnit.text,
                                    cell,
                                  ),
                              ]),
                            if (table.rows.length > _rows &&
                                !_whole.contains(table.title))
                              Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: TextButton(
                                  onPressed: () =>
                                      setState(() => _whole.add(table.title)),
                                  child: Text(
                                    l10n.reportShowAll(
                                      table.rows.length - _rows,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                ),
              ],
            ],
          ],
        ],
      ),
    );
  }

  /// Cómo se llama el periodo: con su nombre si es el de hoy o el anterior, y si no, con
  /// sus fechas.
  static String _title(
    AppLocalizations l10n,
    String locale,
    ReportPeriod period,
    DateTime today,
  ) => switch ((period.span, period.ago(today: today))) {
    (ReportSpan.day, 0) => l10n.reportToday,
    (ReportSpan.day, 1) => l10n.reportYesterday,
    (ReportSpan.week, 0) => l10n.reportWeek,
    (ReportSpan.week, 1) => l10n.reportLastWeek,
    (ReportSpan.month, 0) => l10n.reportMonth,
    (ReportSpan.month, 1) => l10n.reportLastMonth,
    (ReportSpan.month, _) => toBeginningOfSentenceCase(
      DateFormat.yMMMM(locale).format(period.from),
    ),
    _ => rangeLabel(locale, period.from, period.to),
  };

  /// No hay nada que contar además de las cifras principales: las demás están a cero,
  /// ahora y antes, y las tablas, vacías.
  static bool _quiet(Report report) =>
      report.details.every(
        (metric) => metric.value == 0 && metric.previous == 0,
      ) &&
      report.tables.every((table) => table.rows.isEmpty);

  /// Una fila de una tabla: lo primero, lo que es; lo demás, sus cifras a la derecha.
  /// Desde [fadeFrom], más apagadas: son las de antes.
  static Widget _row(
    TextTheme text,
    List<String> cells, {
    bool header = false,
    int? fadeFrom,
  }) {
    final style = header
        ? text.bodySmall?.copyWith(fontWeight: FontWeight.w600)
        : text.bodyMedium?.copyWith(color: AppColors.ink);
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.mist)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (index, cell) in cells.indexed)
              Expanded(
                flex: index == 0 ? 2 : 1,
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Text(
                    cell,
                    textAlign: index == 0 ? TextAlign.start : TextAlign.end,
                    style: style?.copyWith(
                      color: !header && fadeFrom != null && index >= fadeFrom
                          ? AppColors.inkMuted
                          : null,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Una celda, escrita como dice su columna. Sin dato, una raya.
  static String _cell(
    AppLocalizations l10n,
    String locale,
    Report report,
    ReportUnit unit,
    Object? cell,
  ) => switch (cell) {
    null => '—',
    final num number => _written(l10n, locale, report, unit, number.toDouble()),
    _ => '$cell',
  };

  /// Una cifra, como se lee: un importe, una cantidad, un porcentaje o unas horas.
  static String _written(
    AppLocalizations l10n,
    String locale,
    Report report,
    ReportUnit unit,
    double value,
  ) {
    final decimal = NumberFormat('#,##0.#', locale);
    return switch (unit) {
      ReportUnit.money => moneyText(value, report.currency),
      ReportUnit.count || ReportUnit.text => decimal.format(value),
      ReportUnit.percent => l10n.reportPercent(decimal.format(value)),
      ReportUnit.hours => l10n.reportHours(decimal.format(value)),
    };
  }
}

/// De cuándo es el informe: la clase de periodo y, con ella, las flechas para ir al de
/// antes o al de después, o los dos días de unas fechas sueltas.
class _PeriodBar extends StatelessWidget {
  const _PeriodBar({
    required this.period,
    required this.today,
    required this.title,
    required this.dates,
    required this.versus,
    required this.onSpan,
    required this.onMove,
    required this.onPickFrom,
    required this.onPickTo,
  });

  final ReportPeriod period;
  final DateTime today;
  final String title;

  /// Sus fechas, si el título no las dice ya.
  final String? dates;

  /// Con qué se compara; `null` mientras no se sabe.
  final String? versus;
  final void Function(ReportSpan span) onSpan;
  final void Function(ReportPeriod period) onMove;
  final VoidCallback onPickFrom;
  final VoidCallback onPickTo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final earlier = period.earlier(today: today);
    final later = period.later(today: today);
    final range = period.span == ReportSpan.range;
    final below = [?dates, ?versus].join(' · ');
    return Material(
      color: AppColors.white,
      borderRadius: const BorderRadius.all(Radius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // En una pantalla estrecha, lo segundo pasa a la línea de abajo.
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              runSpacing: 12,
              children: [
                Segments<ReportSpan>(
                  selected: period.span,
                  labels: {
                    ReportSpan.day: l10n.reportSpanDay,
                    ReportSpan.week: l10n.reportSpanWeek,
                    ReportSpan.month: l10n.reportSpanMonth,
                    ReportSpan.range: l10n.reportSpanRange,
                  },
                  onSelected: onSpan,
                ),
                if (range)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      LabeledButton(
                        label: l10n.scheduleFrom,
                        value: dayLabel(locale, period.from),
                        onPressed: onPickFrom,
                      ),
                      const SizedBox(width: 8),
                      LabeledButton(
                        label: l10n.scheduleTo,
                        value: dayLabel(locale, period.to),
                        onPressed: onPickTo,
                      ),
                    ],
                  )
                else
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: earlier == null
                            ? null
                            : () => onMove(earlier),
                        tooltip: l10n.reportEarlier,
                        icon: const Icon(Icons.chevron_left),
                      ),
                      ConstrainedBox(
                        constraints: const BoxConstraints(minWidth: 170),
                        child: Text(
                          title,
                          textAlign: TextAlign.center,
                          style: text.titleMedium,
                        ),
                      ),
                      IconButton(
                        // En el periodo de hoy no hay siguiente: aún no ha pasado.
                        onPressed: later == null ? null : () => onMove(later),
                        tooltip: l10n.reportLater,
                        icon: const Icon(Icons.chevron_right),
                      ),
                    ],
                  ),
              ],
            ),
            if (below.isNotEmpty) ...[
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  below,
                  style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Una de las cifras principales: grande, con cuánto ha cambiado y lo que era antes.
class _HeadlineCard extends StatelessWidget {
  const _HeadlineCard({
    required this.label,
    required this.value,
    required this.previous,
    required this.change,
    required this.compact,
  });

  final String label;
  final String value;
  final String previous;

  /// Cuánto ha cambiado, en tanto por ciento; `null` si no hay con qué comparar.
  final double? change;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final change = this.change;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Con cuatro en fila algún rótulo ocupa dos líneas: se les deja sitio a todos,
          // para que las cifras queden a la misma altura.
          ConstrainedBox(
            constraints: BoxConstraints(minHeight: compact ? 46 : 0),
            child: Text(
              label,
              style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
            ),
          ),
          const SizedBox(height: 6),
          // Una cifra larga se encoge antes que partirse.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value,
              maxLines: 1,
              style: text.headlineMedium?.copyWith(
                fontSize: compact ? 26 : 32,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const Spacer(),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              // Sube o baja, sin juzgarlo con un color: que suban las devoluciones no es
              // bueno, y la flecha sola ya lo dice.
              if (change != null)
                Semantics(
                  label: change > 0
                      ? l10n.reportUp(_percent(locale, change))
                      : l10n.reportDown(_percent(locale, change)),
                  excludeSemantics: true,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        change > 0 ? Icons.arrow_upward : Icons.arrow_downward,
                        size: 14,
                        color: AppColors.ink,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        l10n.reportPercent(_percent(locale, change)),
                        style: text.bodySmall?.copyWith(
                          color: AppColors.ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              Text(previous, style: text.bodySmall),
            ],
          ),
        ],
      ),
    );
  }

  /// El cambio sin signo y sin decimales de más: «9», «12,5».
  static String _percent(String locale, double change) =>
      NumberFormat('#,##0.#', locale).format(change.abs());
}
