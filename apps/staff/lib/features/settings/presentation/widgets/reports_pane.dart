import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';

import '../../../../core/ui/client_words.dart';
import '../../../../core/ui/money_text.dart';

import 'package:embed_shared/ui/widgets/notice_banner.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/reports_editor.dart';
import '../../application/settings_ports.dart';
import '../../domain/model/report.dart';
import '../../domain/model/settings_failure.dart';
import 'settings_card.dart';
import 'settings_failure_text.dart';

/// El apartado «Informes»: las cifras del centro en un periodo, cada una junto a la del
/// periodo anterior, y sus tablas de detalle. Se elige de qué (ventas, profesionales,
/// agenda…) y de cuándo, y se puede guardar en Excel para el contador.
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

  ReportBlock _block = ReportBlock.sales;
  ReportSpan _span = ReportSpan.month;

  /// Las tablas de las que se enseñan todas las filas, por su título.
  final _whole = <String>{};
  bool _saving = false;
  bool _saved = false;
  SettingsFailure? _failure;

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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final today = ref.watch(reportsTodayProvider);
    final day = today.value;
    final period = day == null ? null : _span.around(day);
    final ReportQuery? query = period == null
        ? null
        : (block: _block, from: period.from, to: period.to);
    final report = query == null ? null : ref.watch(reportProvider(query));
    final loaded = report?.value;
    final failure = _failure;
    final dates = DateFormat.yMMMd(locale);

    String blockName(ReportBlock block) => switch (block) {
      ReportBlock.sales => l10n.reportSales,
      ReportBlock.professionals => l10n.reportProfessionals,
      ReportBlock.agenda => l10n.reportAgenda,
      ReportBlock.clients => ClientWords.of(context).pluralTitle,
      ReportBlock.compliance => l10n.reportCompliance,
      ReportBlock.cash => l10n.reportCash,
    };

    String range(DateTime from, DateTime to) => from == to
        ? dates.format(from)
        : l10n.reportRange(dates.format(from), dates.format(to));

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(40, 32, 40, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.settingsReports, style: text.headlineMedium),
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final block in ReportBlock.values)
                OptionButton(
                  pill: true,
                  label: blockName(block),
                  selected: _block == block,
                  onTap: () => setState(() {
                    _block = block;
                    _saved = false;
                    _failure = null;
                  }),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final span in ReportSpan.values)
                OptionButton(
                  pill: true,
                  label: switch (span) {
                    ReportSpan.today => l10n.reportToday,
                    ReportSpan.week => l10n.reportWeek,
                    ReportSpan.month => l10n.reportMonth,
                    ReportSpan.lastMonth => l10n.reportLastMonth,
                  },
                  selected: _span == span,
                  onTap: () => setState(() {
                    _span = span;
                    _saved = false;
                    _failure = null;
                  }),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  period == null
                      ? ''
                      : loaded == null
                      ? range(period.from, period.to)
                      : l10n.reportCompared(
                          range(period.from, period.to),
                          range(loaded.previousFrom, loaded.previousTo),
                        ),
                  style: muted,
                ),
              ),
              if (_saved) ...[
                Text(
                  l10n.reportSaved,
                  style: text.bodyMedium?.copyWith(color: AppColors.success),
                ),
                const SizedBox(width: 12),
              ],
              OutlinedButton(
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
                child: Text(l10n.reportSave),
              ),
            ],
          ),
          const SizedBox(height: 14),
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
            LayoutBuilder(
              builder: (context, constraints) => Wrap(
                spacing: _gap,
                runSpacing: _gap,
                children: [
                  for (final metric in loaded.metrics)
                    _MetricCard(
                      // Tres por fila, repartiendo el ancho.
                      width: (constraints.maxWidth - 2 * _gap) / 3,
                      metric: metric,
                      value: _written(
                        l10n,
                        locale,
                        loaded,
                        metric.unit,
                        metric.value,
                      ),
                      previous: l10n.reportPrevious(
                        _written(
                          l10n,
                          locale,
                          loaded,
                          metric.unit,
                          metric.previous,
                        ),
                      ),
                    ),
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
                                  l10n.reportShowAll(table.rows.length - _rows),
                                ),
                              ),
                            ),
                        ],
                      ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  /// Una fila de una tabla: lo primero, lo que es; lo demás, sus cifras a la derecha.
  static Widget _row(
    TextTheme text,
    List<String> cells, {
    bool header = false,
  }) {
    final style = header
        ? text.bodySmall?.copyWith(fontWeight: FontWeight.w600)
        : text.bodyMedium?.copyWith(color: AppColors.ink);
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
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

/// Una cifra, con la del periodo anterior debajo.
class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.width,
    required this.metric,
    required this.value,
    required this.previous,
  });

  final double width;
  final ReportMetric metric;
  final String value;
  final String previous;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      width: width,
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            metric.label,
            style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: text.headlineMedium?.copyWith(
              fontSize: 24,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(previous, style: text.bodySmall),
        ],
      ),
    );
  }
}
