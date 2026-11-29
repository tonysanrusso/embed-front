import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:embed_shared/ui/app_colors.dart';
import 'package:embed_shared/ui/widgets/option_button.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/settings_ports.dart';
import '../../domain/model/activity_entry.dart';
import '../../domain/model/settings_failure.dart';
import 'activity_text.dart';
import 'settings_card.dart';
import 'settings_failure_text.dart';
import 'spoken_moment.dart';

/// El apartado «Registro de actividad»: quién ha cambiado qué en el centro, y cuándo, de lo
/// más reciente a lo más antiguo. Solo se consulta: lo escribe el servidor con cada cambio.
class ActivityPane extends ConsumerStatefulWidget {
  const ActivityPane({super.key});

  @override
  ConsumerState<ActivityPane> createState() => _ActivityPaneState();
}

class _ActivityPaneState extends ConsumerState<ActivityPane> {
  final _entries = <ActivityEntry>[];
  int _pages = 0;
  bool _hasMore = true;
  bool _loading = false;
  SettingsFailure? _failure;
  ActivityPeriod _period = ActivityPeriod.all;

  /// Lo que se pide va numerado: si se cambia de periodo mientras llega una respuesta, la
  /// del periodo anterior ya no cuenta.
  int _request = 0;

  void _show(ActivityPeriod period) {
    if (period == _period) {
      return;
    }
    _period = period;
    _entries.clear();
    _pages = 0;
    _hasMore = true;
    _more();
  }

  @override
  void initState() {
    super.initState();
    _more();
  }

  /// Pide el tramo siguiente, más antiguo.
  Future<void> _more() async {
    final request = ++_request;
    setState(() {
      _loading = true;
      _failure = null;
    });
    try {
      final page = await ref
          .read(reportsGatewayProvider)
          .activity(page: _pages, since: _period.since(DateTime.now()));
      if (request != _request) {
        return;
      }
      _entries.addAll(page.entries);
      _pages++;
      _hasMore = page.hasMore;
    } on SettingsFailure catch (failure) {
      if (request != _request) {
        return;
      }
      _failure = failure;
    }
    if (mounted) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final muted = text.bodyMedium?.copyWith(color: AppColors.inkMuted);
    final failure = _failure;
    final now = DateTime.now();
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(40, 32, 40, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.settingsActivity, style: text.headlineMedium),
          const SizedBox(height: 18),
          SettingsFrame(
            title: l10n.activityCard,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.activityAbout, style: muted),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final period in ActivityPeriod.values)
                      OptionButton(
                        label: switch (period) {
                          ActivityPeriod.all => l10n.activityPeriodAll,
                          ActivityPeriod.today => l10n.activityPeriodToday,
                          ActivityPeriod.week => l10n.activityPeriodWeek,
                          ActivityPeriod.month => l10n.activityPeriodMonth,
                        },
                        selected: period == _period,
                        pill: true,
                        onTap: () => _show(period),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                if (_entries.isEmpty && !_loading && failure == null) ...[
                  const Divider(height: 1, color: AppColors.line),
                  const SizedBox(height: 12),
                  Text(l10n.activityEmpty, style: muted),
                ],
                for (final entry in _entries) ...[
                  const Divider(height: 1, color: AppColors.line),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                activityText(l10n, entry.action),
                                style: text.titleMedium,
                              ),
                              Text(switch (entry.actor) {
                                ActivityActor.employee =>
                                  entry.actorName ?? l10n.activityByFormer,
                                ActivityActor.platform =>
                                  l10n.activityByPlatform,
                                ActivityActor.system => l10n.activityBySystem,
                              }, style: muted),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          spokenMoment(l10n, locale, entry.at, now),
                          style: muted,
                        ),
                      ],
                    ),
                  ),
                ],
                if (failure != null) ...[
                  const Divider(height: 1, color: AppColors.line),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          settingsFailureText(l10n, failure),
                          style: muted,
                        ),
                      ),
                      TextButton(onPressed: _more, child: Text(l10n.retry)),
                    ],
                  ),
                ] else if (_loading)
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (_hasMore) ...[
                  const Divider(height: 1, color: AppColors.line),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton(
                      onPressed: _more,
                      child: Text(l10n.activityMore),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
